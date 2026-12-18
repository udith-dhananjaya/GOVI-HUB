# GoviHub daily market prices

Farmers can see dated wholesale and retail reference prices, compare the two latest reports, and review up to seven available reporting dates before entering their own selling price. The app keeps the existing product editor and camera flow. No production records, Firebase rules, or scheduled writes were activated for this implementation.

## Source investigation

| Source | Available material | Import decision |
| --- | --- | --- |
| [HARTI Daily Food Commodities Bulletin](https://www.harti.gov.lk/daily-price.php) | The public archive lists dates, languages and report downloads. The index does not expose the price rows as HTML data. HARTI also describes a separate [market price service](https://www.harti.gov.lk/mobitel-price.php). | No documented public daily API, CSV or Excel feed was verified. The market price service was not treated as an API. |
| [CBSL Daily Price Report](https://www.cbsl.gov.lk/statistics/economic-indicators/price-report) | Date-indexed PDF reports. A [30 April 2026 sample](https://www.cbsl.gov.lk/sites/default/files/cbslweb_documents/statistics/pricerpt/price_report_20260430_e.pdf#page=2) shows wholesale and retail columns split by market and report day. CBSL also [publishes holiday notices](https://www.cbsl.gov.lk/sites/default/files/cbslweb_documents/statistics/pricerpt/price_report_20260415_e.pdf#page=1). | No documented public API, daily CSV or Excel export was verified. The indexed PDF was readable during research. A direct programmatic download from the development setup returned HTTP 403. |

Public page access and source attribution alone do not establish permission for recurring automated downloads or redistribution. No explicit terms covering this use were verified. Obtain publisher permission or a published reuse licence before publishing either source in GoviHub. Record the approved report locations and permitted access rate. The importer accepts neither arbitrary PDF content nor a guessed source API.

For a future approved PDF adapter, use [pdfplumber](https://github.com/jsvine/pdfplumber) on the dated table page. Identify the table by its title, verify its date and the complete market, type, unit and day headers, then extract cells by their table boundaries. Compare extracted rows against several reports with different layouts, missing cells and holidays before enabling it. Keep prices from the table's explicit current-day columns. Reject changed columns and unreadable or scanned reports for manual review. No PDF parser is enabled in this release.

## Prepare and validate an approved CSV

Copy only checked observations from one authorized report into a UTF-8 CSV outside the repository for local import, or use an approved CSV feed. Use this exact header.

```csv
product,market,district,unit,kind,min_lkr,max_lkr,price_date,publication_date,source,source_url
```

- Use a catalog name, catalog ID or alias. Use the market and district from the report or a verified geographical reference. The catalog contains names and aliases in English, Sinhala and Tamil.
- Use the reported unit and type. Accepted units are `kg`, `gram`, `litre` and `piece`. Accepted types are `wholesale` and `retail`. A price must be for one of the indicated units. Leave out rows whose unit, pack size or price type cannot be established.
- Use plain positive LKR decimals with up to two decimal places and no thousands separators. For a single price leave `max_lkr` blank. For a range record both limits. Omit unavailable observations.
- Use `YYYY-MM-DD` for the observed price date and actual report publication date. Use `HARTI` or `CBSL` and the official HTTPS report URL. One file represents one publication.

```powershell
python scripts/market_prices.py --csv "C:\path\to\approved_report.csv"
```

This dry run validates the file without Firestore credentials or writes. An identical import is idempotent. An older report from the same source is skipped. Conflicting replacements for an existing observation are rejected. A missing feed, holiday or outdated scheduled file preserves the previous snapshot. Validation rejects malformed HTML, unknown products or units, bad dates, invalid prices and oversized inputs.

## Schedule and authorization

The workflow skips the publish job even if repository variables are already configured. An approved workflow change must remove the explicit `false` condition before those variables can enable writes.

The GitHub Actions workflow is prepared for a daily check at 18:47 Asia/Colombo, corresponding to 13:17 UTC. This is an evening check after market hours. The sources did not specify a reliable publication hour in the material inspected. Adjust the schedule after confirming the feed's availability with its publisher. A scheduled run checks one authorized CSV URL and accepts only a publication dated that day in Sri Lanka. It runs on GitHub's hosted runner. Manual validation can use a repository-relative approved CSV path or the configured feed. A locally stored CSV can be validated from PowerShell without adding it to Git.

Before production use, deploy the reader rules separately with approval, establish authorized source reuse, and configure a dedicated keyless importer.

1. Use a Google Cloud [Workload Identity Federation provider](https://github.com/google-github-actions/auth) trusted only for this repository, `refs/heads/main`, and `.github/workflows/market-prices.yml`. Bind the principal to the dedicated service account with `roles/iam.workloadIdentityUser`. Prefer stable repository ID claims where possible. Protect the `market-price-production` environment and limit deployments to `main`.
2. Assign the importer a [custom Firestore IAM role](https://firebase.google.com/docs/firestore/security/iam) with document get, create and update permissions. Scope its binding to the existing database where supported. Firestore IAM does not enforce collection paths for this server writer, so use a dedicated identity, restricted workflow and protected environment. The importer itself writes only `marketPrices/latest`. Remove the binding when testing is complete if automation is still awaiting approval.
3. Set `MARKET_PRICE_PROJECT`, `MARKET_PRICE_WIF_PROVIDER`, and `MARKET_PRICE_SERVICE_ACCOUNT` through GitHub environment or repository variables. Set the repository variable `MARKET_PRICE_CSV_URL` to an approved UTF-8 feed when available. The publish job requires the repository variable `MARKET_PRICE_WRITES_ENABLED=true`. Leave it unset until the owner approves publishing. Manual runs default to validation. Use environment approval on a first production run before deciding whether to permit unattended runs.
4. To perform an approved local publish with separately configured Application Default Credentials, explicitly set `MARKET_PRICE_WRITES_ENABLED=true` for that process and run `python scripts/market_prices.py --csv <absolute-path> --project <project-id> --write`. Use least-privilege credentials and keep them outside the source tree. The Firebase Spark database's existing free quota covers this design. [Firestore free quota](https://firebase.google.com/docs/firestore/pricing)

## Firestore and the app

`marketPrices/latest` contains a schema number, the most recent publication date per source, a server `updatedAt` timestamp, and a bounded list of price series. Each series is keyed by source, product, market, district, price type and unit. Each observation stores integer LKR cents, the observed date, the actual publication date and the official link. Up to seven latest observations per series fit in the same document. This lets the dashboard, filters and history share a single read and eliminates a request per product. A comparison precondition on the prior document version prevents a concurrent write from replacing a newer snapshot. Authenticated farmer and customer profiles may read the document. App clients have no write permissions.

The app shares the recent in-memory result and falls back to the Firestore device cache on a network failure. The dashboard remains usable while prices load. The list shows report dates and marks older prices. Cached prices have an offline label. The editor matches exact catalog aliases and compatible units. When reports have the same date it prefers the chosen district and then wholesale. The reference has no effect on entered prices or whether a product can be saved.

Each comparison uses the two latest available observations for one series, even when the reports are several days apart. A series keeps the product, market, district, source, price type and unit together. When a report contains a range, the card shows both endpoints and the change uses the range midpoint. A record with no earlier observation shows a clear unavailable message. An unchanged price has its own neutral indicator.

The history page lists up to seven actual observations, newest first, and highlights the latest price. The list replaces the chart so farmers can read the dates and amounts directly. Product switching stays in the selected market and price type. The market illustrations were generated for GoviHub and optimized for use as local thumbnails. Catalog IDs without an illustration use a leaf placeholder.

## Files

| File | Purpose |
| --- | --- |
| `assets/market_products.json` | Controlled commodity IDs, translations and aliases shared by Python and Flutter. |
| `scripts/market_prices.py` | Validates, deduplicates, merges and optionally writes an approved CSV. |
| `scripts/market_requirements.txt` | Firestore client used only when publishing. |
| `scripts/test_market_prices.py` | Exercises CSV parsing, official link validation, range and duplicate handling, missing feeds and preservation of newer data. Test amounts are synthetic. |
| `.github/workflows/market-prices.yml` | Scheduled and manual jobs, validation, and gated OIDC authentication. |
| `.gitignore` | Excludes GitHub Actions temporary Google credential files. |
| `lib/services/market_price_service.dart` | Catalog lookup, unit-safe references, calculations, bounded loading and caching. |
| `lib/screen/market_prices_screen.dart` | Dashboard preview, comparison cards, filters, dated history list and form reference. |
| `test/market_prices_test.dart` | Unit and widget checks for matching, units, dates, prices and cached UI. Test amounts are synthetic. |
| `lib/main.dart`, `lib/routes/app_routes.dart` | Routes to the farmer's market price screen through the existing role guard. |
| `lib/screen/farmer_dashboard.dart`, `lib/screen/add_product.dart` | Adds market prices to the dashboard and an optional reference to Add and Edit Product. |
| `lib/l10n/app_en.arb`, `lib/l10n/app_si.arb`, `lib/l10n/app_ta.arb` | Source translations. |
| `lib/l10n/app_localizations.dart`, `lib/l10n/app_localizations_en.dart`, `lib/l10n/app_localizations_si.dart`, `lib/l10n/app_localizations_ta.dart` | Generated localization accessors. |
| `pubspec.yaml` | Registers the shared catalog and market illustrations. |
| `firestore.rules` | Adds read-only access to the market snapshot for app accounts. |
| `test/firestore_product_images.mjs` | Extends the existing local Firestore rules harness with market snapshot permissions. |
| `PROJECT_PROGRESS.md` | Records verified results and remaining setup. |
| `MARKET_PRICE_GUIDE.md` | Explains data provenance, operation, security and the viva demonstration. |

## University viva

Show the dashboard and change a market or wholesale filter. Open a product to explain the source, actual report date and missing dates. Show how an alias in Sinhala, Tamil or English finds the same commodity. Demonstrate that switching the selling unit removes an incompatible reference and that the farmer can enter any valid selling price. Explain the single cached document, role-based read access and duplicate protection. If production data is still awaiting reuse approval, demonstrate with a clearly labelled local test and describe the live import as pending.

### Run the historical CBSL demo

Place `GoviHub_demo.json` in the project root. Its `GOVIHUB_PRICE_DEMO` value is the Base64-encoded snapshot for Dambulla on 5 and 6 January 2026. A Flutter debug build reads it locally and labels the historical observations **Demo Data**. Other build modes continue reading Firestore.

```powershell
flutter test --dart-define-from-file=GoviHub_demo.json
flutter run -d <wireless-device-id> --dart-define-from-file=GoviHub_demo.json
```

On Windows, this snapshot can exceed the batch command limit when Flutter adds its Gradle arguments. The tested workaround builds the debug APK through the Gradle Java wrapper with the original encoded define in the process-only `ORG_GRADLE_PROJECT_dart-defines` variable. For an in-place update, install that APK with `adb install -r` and open GoviHub on the phone.
