"""Validate approved market-price CSV and atomically update one Firestore view."""

import argparse
import csv
from datetime import date, datetime, timedelta, timezone
from decimal import Decimal
import io
import json
import os
from pathlib import Path
import re
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener

CATALOG = Path(__file__).resolve().parents[1] / "assets" / "market_products.json"
SOURCES = {
    "HARTI": {"harti.gov.lk", "www.harti.gov.lk"},
    "CBSL": {"cbsl.gov.lk", "www.cbsl.gov.lk"},
}
COLUMNS = (
    "product", "market", "district", "unit", "kind", "min_lkr", "max_lkr",
    "price_date", "publication_date", "source", "source_url",
)
UNITS = {"kg", "gram", "litre", "piece"}
KINDS = {"wholesale", "retail"}
MAX_CSV_BYTES = 256_000
MAX_SERIES = 400
COLOMBO = timezone(timedelta(hours=5, minutes=30))


def normalise(value):
    return " ".join(value.lower().strip().split())


def product_lookup():
    entries = json.loads(CATALOG.read_text(encoding="utf-8"))
    return {
        normalise(name): product
        for product in entries
        for name in [product["id"], *product["names"].values(), *product["aliases"]]
    }


def parse_date(value):
    try:
        parsed = date.fromisoformat(value)
    except ValueError:
        raise ValueError("Use YYYY-MM-DD for dates.") from None
    if parsed.isoformat() != value:
        raise ValueError("Use YYYY-MM-DD for dates.")
    return parsed


def cents(value):
    if not re.fullmatch(r"(?:0|[1-9][0-9]{0,5})(?:\.[0-9]{1,2})?", value):
        raise ValueError("Prices must be ungrouped LKR values with up to two decimals.")
    result = int(Decimal(value) * 100)
    if result <= 0:
        raise ValueError("Use a positive price; omit unavailable observations.")
    return result


def https_url(value):
    try:
        url = urlsplit(value)
        port = url.port
    except ValueError:
        raise ValueError("Use a valid HTTPS URL.") from None
    if (
        len(value) > 450 or url.scheme != "https" or not url.hostname
        or url.username or url.password or port is not None or url.fragment
        or any(character.isspace() for character in value)
    ):
        raise ValueError("Use a plain HTTPS URL without credentials.")
    return url


def parse_csv(raw, today):
    if len(raw) > MAX_CSV_BYTES:
        raise ValueError("CSV exceeds the size limit.")
    reader = csv.DictReader(io.StringIO(raw.decode("utf-8-sig")), strict=True)
    if tuple(reader.fieldnames or ()) != COLUMNS:
        raise ValueError("CSV header does not match the documented format.")
    catalog = product_lookup()
    series = {}
    report = None
    for line, raw_row in enumerate(reader, start=2):
        try:
            if None in raw_row or any(value is None for value in raw_row.values()):
                raise ValueError("Wrong number of columns.")
            row = {key: value.strip() for key, value in raw_row.items()}
            product = catalog.get(normalise(row["product"]))
            if not product or row["unit"] not in UNITS or row["kind"] not in KINDS:
                raise ValueError("Unknown product, unit or price type.")
            if not all(1 <= len(row[key]) <= 80 and row[key].isprintable()
                       for key in ("market", "district")):
                raise ValueError("A market and district are required.")
            source = row["source"]
            official_url = https_url(row["source_url"])
            if (
                official_url.hostname not in SOURCES.get(source, set())
                or official_url.path in ("", "/") or official_url.query
            ):
                raise ValueError("Source URL must belong to the specified official source.")
            priced = parse_date(row["price_date"])
            published = parse_date(row["publication_date"])
            if not priced <= published <= today:
                raise ValueError("Dates must be chronological and not in the future.")
            report_key = (source, row["publication_date"], row["source_url"])
            if report is not None and report != report_key:
                raise ValueError("Import one official report per CSV.")
            report = report_key
            low = cents(row["min_lkr"])
            high = cents(row["max_lkr"]) if row["max_lkr"] else low
            if high < low:
                raise ValueError("Maximum price is below minimum price.")
            key = series_key({
                "productId": product["id"], "market": row["market"],
                "district": row["district"], "unit": row["unit"],
                "kind": row["kind"], "source": source,
            })
            observation = {
                "date": row["price_date"], "published": row["publication_date"],
                "low": low, "high": high, "url": row["source_url"],
            }
            item = {
                "productId": product["id"], "market": row["market"],
                "district": row["district"], "unit": row["unit"],
                "kind": row["kind"], "source": source, "history": [observation],
            }
            if key in series:
                if series[key]["history"] != item["history"]:
                    raise ValueError("Conflicting observations for the same series.")
            else:
                series[key] = item
        except ValueError as error:
            raise ValueError(f"CSV line {line}: {error}") from None
    if not series or len(series) > MAX_SERIES:
        raise ValueError("CSV must contain between 1 and 400 distinct series.")
    return report, series


def series_key(series):
    return tuple(normalise(series[name]) for name in (
        "source", "productId", "market", "district", "unit", "kind",
    ))


def merge_snapshot(existing, report, incoming):
    if existing and existing.get("schema") != 1:
        raise ValueError("Unexpected Firestore schema.")
    source, published, _ = report
    source_dates = dict(existing.get("sourceDates", {}))
    if published < source_dates.get(source, ""):
        return None
    stored = {series_key(row): row for row in existing.get("series", [])}
    for key, item in incoming.items():
        observation = item["history"][0]
        history = stored.get(key, {}).get("history", [])
        if history and observation["date"] < history[0]["date"]:
            continue
        same_day = next((old for old in history if old["date"] == observation["date"]), None)
        if same_day:
            if same_day != observation:
                raise ValueError("Conflicting data for an already published price date.")
            continue
        stored[key] = {**item, "history": [observation, *history[:6]]}
    source_dates[source] = published
    result = {
        "schema": 1, "sourceDates": source_dates,
        "series": [stored[key] for key in sorted(stored)],
    }
    if len(stored) > MAX_SERIES or len(json.dumps(result).encode()) > 700_000:
        raise ValueError("Snapshot exceeds the configured Firestore size budget.")
    prior = {key: value for key, value in existing.items() if key != "updatedAt"}
    return None if result == prior else result


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def download_csv(url):
    https_url(url)
    request = Request(url, headers={"User-Agent": "GoviHub market price importer"})
    try:
        with build_opener(NoRedirect).open(request, timeout=20) as response:
            return response.read(MAX_CSV_BYTES + 1)
    except HTTPError as error:
        if error.code in (404, 410):
            return None
        raise ValueError(f"CSV feed returned HTTP {error.code}.") from None
    except (TimeoutError, URLError):
        raise ValueError("CSV feed is unreachable.") from None


def write_snapshot(project, report, series):
    from google.auth.exceptions import GoogleAuthError
    from google.api_core.exceptions import GoogleAPICallError
    from google.cloud import firestore

    try:
        client = firestore.Client(project=project)
        ref = client.document("marketPrices/latest")
        snapshot = ref.get()
        result = merge_snapshot(snapshot.to_dict() or {}, report, series)
        if result is None:
            print("No new prices. Snapshot preserved.")
            return
        result["updatedAt"] = firestore.SERVER_TIMESTAMP
        if snapshot.exists:
            ref.update(result, option=client.write_option(last_update_time=snapshot.update_time))
        else:
            ref.create(result)
        print(f"Updated market price snapshot with {len(result['series'])} series.")
    except (GoogleAPICallError, GoogleAuthError) as error:
        raise ValueError(f"Firestore write did not complete ({type(error).__name__}).") from None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--csv", type=Path)
    source.add_argument("--csv-url")
    parser.add_argument("--project")
    parser.add_argument("--write", action="store_true")
    parser.add_argument("--today-only", action="store_true")
    args = parser.parse_args()
    if args.write and (
        os.getenv("MARKET_PRICE_WRITES_ENABLED") != "true"
        or not args.project or os.getenv("FIRESTORE_EMULATOR_HOST")
    ):
        parser.error("Writes require an approved project and MARKET_PRICE_WRITES_ENABLED=true.")
    today = datetime.now(COLOMBO).date()
    try:
        if args.csv:
            with args.csv.open("rb") as file:
                raw = file.read(MAX_CSV_BYTES + 1)
        else:
            raw = download_csv(args.csv_url)
        if raw is None:
            print("No report available. Snapshot preserved.")
            return
        report, series = parse_csv(raw, today)
        if args.today_only and report[1] != today.isoformat():
            print("No report published today in Sri Lanka. Snapshot preserved.")
            return
        print(f"Validated {len(series)} price series for {report[0]}, published {report[1]}.")
        if args.write:
            write_snapshot(args.project, report, series)
    except (ValueError, UnicodeError, csv.Error) as error:
        parser.exit(1, f"Market price import stopped: {error}\n")
    except (ImportError, OSError):
        parser.exit(1, "Market price import stopped: input or runtime is unavailable.\n")


if __name__ == "__main__":
    main()
