import csv
from datetime import date
import io
import unittest
from unittest.mock import patch
from urllib.error import HTTPError

from market_prices import COLUMNS, download_csv, merge_snapshot, parse_csv


TODAY = date(2026, 12, 16)


def row(**changes):
    return {
        "product": "තක්කාලි", "market": "Test Market", "district": "Matale",
        "unit": "kg", "kind": "wholesale", "min_lkr": "123.45", "max_lkr": "150",
        "price_date": "2026-12-15", "publication_date": "2026-12-15",
        "source": "CBSL", "source_url": "https://www.cbsl.gov.lk/statistics/economic-indicators/price-report",
        **changes,
    }


def csv_bytes(*rows):
    text = io.StringIO()
    writer = csv.DictWriter(text, fieldnames=COLUMNS)
    writer.writeheader()
    writer.writerows(rows)
    return text.getvalue().encode()


class ImportTests(unittest.TestCase):
    def test_alias_ranges_and_exact_cents(self):
        _, rows = parse_csv(csv_bytes(row(), row(product="தக்காளி")), TODAY)
        (series,) = rows.values()
        self.assertEqual(series["productId"], "tomato")
        self.assertEqual(series["history"][0]["low"], 12345)
        self.assertEqual(series["history"][0]["high"], 15000)

    def test_bad_input_is_rejected(self):
        for changes in (
            {"unit": "bag"},
            {"kind": "unspecified"},
            {"product": "unknown"},
            {"min_lkr": "0"},
            {"min_lkr": ""},
            {"min_lkr": "12.001"},
            {"max_lkr": "100"},
            {"price_date": "2026-12-16"},
            {"publication_date": "2026-12-17"},
            {"source_url": "https://www.cbsl.gov.lk.invalid/"},
            {"source_url": "https://www.cbsl.gov.lk/"},
            {"source_url": "https://www.cbsl.gov.lk/example?query=value"},
        ):
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                parse_csv(csv_bytes(row(**changes)), TODAY)
        with self.assertRaises(ValueError):
            parse_csv(b"<html>Report unavailable</html>", TODAY)
        with self.assertRaises(ValueError):
            parse_csv(csv_bytes(), TODAY)

    def test_duplicate_guard_and_separate_series(self):
        with self.assertRaisesRegex(ValueError, "Conflicting"):
            parse_csv(csv_bytes(row(), row(min_lkr="122")), TODAY)
        _, series = parse_csv(csv_bytes(row(), row(unit="gram"), row(kind="retail")), TODAY)
        self.assertEqual(len(series), 3)

    def test_repeat_and_older_report_do_not_write(self):
        report, series = parse_csv(csv_bytes(row()), TODAY)
        first = merge_snapshot({}, report, series)
        self.assertIsNone(merge_snapshot(first, report, series))
        earlier, old_series = parse_csv(csv_bytes(row(
            price_date="2026-12-14", publication_date="2026-12-14",
        )), TODAY)
        self.assertIsNone(merge_snapshot(first, earlier, old_series))
        newer, new_series = parse_csv(csv_bytes(row(
            price_date="2026-12-16", publication_date="2026-12-16", min_lkr="130",
        )), TODAY)
        updated = merge_snapshot(first, newer, new_series)
        self.assertEqual(
            [point["low"] for point in updated["series"][0]["history"]],
            [13000, 12345],
        )
        self.assertEqual(len(first["series"][0]["history"]), 1)

    def test_missing_or_failed_download(self):
        for status in (404, 403):
            with patch("market_prices.build_opener") as opener:
                opener.return_value.open.side_effect = HTTPError(
                    "https://example.invalid/", status, "", {}, None,
                )
                if status == 404:
                    self.assertIsNone(download_csv("https://example.invalid/"))
                else:
                    with self.assertRaisesRegex(ValueError, "HTTP 403"):
                        download_csv("https://example.invalid/")
