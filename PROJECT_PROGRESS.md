# GoviHub project progress

| Phase | Status and files |
|---|---|
| 1. Project repair | Verified the Android Firebase client and build configuration. Replaced the counter template in `test/widget_test.dart`. Dependency resolution succeeded. Baseline analysis reported 45 deprecation notices and no errors. Three widget tests passed. The baseline APK installed over wireless debugging, rendered, and became the foreground activity. |
| 2. Authentication | Added `auth_service.dart`, `user_profile_service.dart`, phone verification and session screens, revised registration and login, and protected dashboard routing. Preserved existing email/password login and the legacy profile name. Supports missing-profile recovery and Firebase sign-out. |
| 3. Farmer products | Connected product add, edit, list, details, and confirmed removal through `product_service.dart` and the existing farmer routes. Removed listings are archived to preserve order history. See Camera-only product photos for the Firestore photo implementation. |
| 4. Marketplace | Connected `browse_products.dart`, customer dashboard, product details, and public farmer profiles. Added search and category, district, unit, price, quantity, and availability filters. |
| 5. Matching | Added a matching route, fixed-precision price and quantity handling, preferred district ordering, seller information, and estimated totals. Matching requires the chosen unit to agree with the listing unit. |
| 6. Purchase requests | Added transactional submit and status transitions in `purchase_request_service.dart`. Acceptance and the stock decrement are atomic. The customer and farmer view the same request state. |
| 7. Ratings and reports | Added `trust_service.dart` and connected the existing review and rating screens. Completed orders allow one review per request. Product and user reports are written to a private collection. |
| 8. Profiles and notifications | Connected profile views and edits. Purchase transitions write recipient-only notifications, with read state and navigation to the related request. |
| 9. Security and quality | Added `firestore.rules` and `firebase.json`. Firebase accepted the rules and passed eight synthetic permission checks covering private profiles, role changes, notification visibility, and report access. The rules remain local. Added `test/domain_test.dart`. |
| 10. Git and documentation | Initialized a local-only `main` branch. Added Firebase configuration, build output, local Android settings, signing artifacts, and archives to ignore rules. Wrote `README.md` and `AGENTS.md`. |

## Marketplace reliability

- Product edits compare the full listing against the copy opened by the farmer. A stale form cannot overwrite newer listing changes, and retrying a saved edit succeeds without another write.
- Request notifications open their request even if marking the notification as read fails. Concurrent read updates keep the first read timestamp.
- Flutter analysis reported zero errors and warnings. All nine tests passed, including a regression test for concurrent listing changes. The notification change still needs a live-device test with a purchase request.
- Fixed the farmer Edit route to open the selected listing with prefilled fields and localized Edit Product and Update Product labels. The regression tests cover a price-only save that preserves the listing ID and image, and a separate empty create form.

## Integrated verification

- Flutter analysis reported zero errors and warnings, with 50 SDK deprecation notices.
- All eight Flutter tests passed. They cover both role selections, saved Tamil locale, signed-out route protection, Sri Lankan mobile validation, legacy profiles, matching, and fixed-precision totals.
- The final debug APK built and installed on Android 16 over Wireless Debugging. The existing farmer session restored and the dashboard rendered with live Firestore reads. Android blocked automated taps, so deeper on-device interaction requires a manual pass. No Firebase records were created or changed during the device check.
- Firebase's syntax check reported zero rules issues. All eight synthetic permissions checks passed.
- The application and tests were committed locally as c7bba4c. The restored Google Services JSON is ignored.

## Firebase configuration and pending verification

- Firebase Phone sign-in is enabled with one configured test number. The Firebase Android app has the matching debug SHA-1 and SHA-256 certificates registered. The updated local Android configuration contains the client for `com.example.govihub`.
- The clean debug APK matched both registered fingerprints, and Gradle generated Firebase resources for the updated Android client. The updated app built, installed, and launched on Android 16 over wireless debugging.
- Sri Lanka was excluded by the most recently verified SMS policy. Live SMS still requires Sri Lanka in the SMS policy and Blaze billing. The manual OTP check used the configured Firebase test number.
- Publication of the local Firestore rules still requires approval. Stock contention, interrupted registration, and notification access remain to be verified on the device.
- Cloud billing is disabled. Live SMS remains subject to the Firebase SMS policy and Blaze billing. Camera photos use Firestore on the existing Spark plan.
- The owner authorized publication to udith-dhananjaya/GOVI-HUB. Git history combines the original GitHub README commit with the two local implementation commits.

## Manual verification reported by the project owner on 15 December 2026

- Farmer OTP authentication with the configured Firebase test number and farmer profile creation in Firestore.
- Login persistence, logout, and customer registration and login.
- Product creation and editing, plus customer product browsing and filtering.
- Customer purchase request submission and the farmer request management and order workflow.

The final Flutter run passed all 11 automated tests. Analysis reported zero errors or warnings and 51 SDK deprecation notices.

## Camera-only product photos

- Farmers take one live photo when creating a listing. The in-app camera defaults to the rear camera and supports flash where available, cancellation, preview, retake, and confirmation. The camera workflow is localized in English, Sinhala, and Tamil.
- Captures are compressed off the UI isolate on Android into metadata-free JPEGs with a maximum dimension of 1024 px and a hard limit of 150 KiB. Firestore stores the bytes in `productImages/{productId}` and keeps an image version on the listing. Creating, replacing, and removing a photo during archive are atomic with the listing update.
- Price-only edits retain the photo and the existing listing ID. Legacy listings remain editable. Dashboard cards, product lists, product details, and request details load photos on demand and cache them by version. The displayed capture time is reported by the device.
- The product image rules are tracked in `firestore.rules`. Deploying them to Firebase is a separate step that requires approval.
- Dart formatting and dependency resolution succeeded. Flutter analysis reported zero errors and warnings, with 52 SDK deprecation notices. All 14 Flutter tests passed, including the new photo requirement, JPEG size and dimension limits, EXIF orientation and GPS removal, and the legacy price-only edit.
- The Firestore rules test covers farmer ownership, public-to-signed-in marketplace visibility, the 150 KiB boundary, atomic replacement and archive, and legacy product edits. Node syntax validation passed. The Firestore test runner download timed out, so execution against the local demo database is pending.
- The initial Android build timed out downloading a CameraX artifact. The app uses Flutter's Camera2 implementation on Android. The debug APK built, installed over Wireless Debugging on the physical Android phone, and became the foreground activity. APK inspection confirmed the camera permission and no audio, gallery, or storage permissions.
- On 16 December 2026, the project owner confirmed on the physical Android phone that camera capture, retake, and confirmation worked in the Add Product flow.
- The project owner also manually verified that product images were saved in Firestore, customers could view those images, and changing a product's price preserved its existing image.

## Next development task

Verify how the app handles two competing purchase requests for the same stock, interrupted registration, and notification access. Review the rules before requesting approval to publish them.

## Daily market price information

- Researched the HARTI daily bulletin archive and CBSL daily price reports. Confirmed dated report listings and wholesale and retail table structure in the CBSL sample. The direct CBSL PDF download was denied with HTTP 403. A documented daily API, spreadsheet feed, and reuse permission remain unconfirmed.
- Added a shared English, Sinhala and Tamil commodity catalog, a Firestore-backed farmer dashboard summary, a searchable and filterable market price screen, a seven-day history chart with gaps, and a read-only reference in Add and Edit Product. References require an exact compatible unit and preserve the farmer's entered price.
- Prepared a locally validated CSV importer, a read-only Firestore rule for app clients, and a GitHub Actions workflow with a publication gate and keyless authentication configuration. Live writes, source redistribution, and rule deployment remain separate approval steps.
- Five portable-Python importer tests passed. The workflow YAML and publication gate parsed successfully. The extended Firestore test file passed Node syntax validation. Its emulator permission assertions were not run on this PC.
- Flutter dependency resolution, localization generation and Dart formatting succeeded. All 18 Flutter tests passed. Flutter analysis reported zero errors and warnings, with 54 SDK deprecation notices.
- The arm64 debug APK built, installed over Wireless Debugging on the connected physical Android phone, and launched successfully. The device check used the existing Firebase configuration with live market-price writes disabled. Manual navigation on the phone is pending.
- See `MARKET_PRICE_GUIDE.md` for source links, the import format, Spark architecture, GitHub setup and viva guidance.

## Historical market demo and Flutter cleanup

- The Daily Market Prices screens read the January 5 and 6, 2026 Dambulla snapshot from `GoviHub_demo.json` in debug builds. The dashboard, list, detail and product reference label those prices as Demo Data. Normal and release builds use the existing Firestore path.
- The farmer dashboard uses the existing session's Firestore profile name, adds a farmer-facing welcome, and places compact market cards above Quick Actions.
- The baseline Flutter analyzer reported 54 informational deprecations, zero warnings and zero errors. The final analyzer reported **No issues found** after migration to standalone Material UI and its generated localization delegates, `RadioGroup`, `activeThumbColor` and `withValues`. The existing dropdowns already use `initialValue`.
- All 22 Flutter tests passed with the original demo file. Tests verified the four exact wholesale prices and changes, both reported dates, wholesale and retail filtering, searches in three languages, the history chart, and manual selling-price edits. They also cover malformed input and the existing authentication, product-edit and camera workflows.
- The main feature files are `lib/services/market_price_service.dart`, `lib/screen/market_prices_screen.dart`, `lib/screen/farmer_dashboard.dart`, and `lib/main.dart`. Localization changes are in the three ARBs and Flutter-generated Dart files. The SDK cleanup replaced the legacy Material import in 45 handwritten Dart files across `lib` and `test`. Dependency changes are in `pubspec.yaml` and `pubspec.lock`. Demo coverage is in `test/market_prices_test.dart` and setup is in `MARKET_PRICE_GUIDE.md`.
- The debug APK built with the original demo definition and launched on the Redmi 14C over Wireless Debugging. Android's accessibility tree confirmed the Demo Data badge, Dambulla market, the historical reporting date, the LKR 425.00 wholesale tomato price and the View All Prices control. Android blocked automated taps. The interactive checks passed in widget tests and are available for a manual handset pass.
- The repository ignores the local historical demo file. The checked-in workflow keeps the publish job disabled even if GitHub variables are present.

## Paddy Fields farmer dashboard

- Applied reference Design 02 to the farmer dashboard. The original wallpaper stays fixed behind the scrolling content. The header includes the leaf mark and existing actions, and the green welcome banner uses the profile name and an original local straw-hat illustration.
- Replaced the oversized grid with compact horizontal Quick Action cards. The market summary uses a white card, a green View All Prices button, and an unavailable state. Recent requests use the existing thumbnail loader and localized status badges. The customer dashboard and backend logic are outside this change.
- Flutter dependency resolution and localization generation succeeded. Analysis reported no issues, and all 26 Flutter tests passed with the demo file. New tests cover section order, navigation, and narrow screens with large text in English, Sinhala and Tamil. The navigation test caught a refresh callback issue that was fixed.
- Built and launched the demo APK on the Redmi 14C over Wireless Debugging. Compared the 720 × 1640 handset capture with Design 02 and condensed the demo price rows so the first request fits above the navigation bar. The final capture is `.dart_tool/govihub-paddy-redmi.png`. It shows four dated prices and a completed request using the agricultural placeholder. Android automation could not target the final market button on the handset. Physical taps and a request with a photo remain for manual verification.
- The project owner visually tested and approved the redesigned dashboard on the Redmi 14C.

## Paddy Fields customer dashboard

- The customer dashboard shares the farmer dashboard wallpaper, leaf branding, header, welcome banner layout, cards, quick actions and navigation styles. It uses the existing session profile name and a locally drawn shopper holding fresh produce.
- Search opens Browse Products with the entered query. Category chips filter the featured preview on the device. The dashboard, browsing and matching routes share a single marketplace subscription when opened from the dashboard.
- The preview shows up to four in-stock listings using the existing photo cache and agricultural fallback. Each card shows the price, unit, quantity and location when available. The cards open the existing product detail route.
- Generated the English, Sinhala and Tamil translations. Dependency resolution succeeded, and Flutter analysis reported no issues. The standard suite passed 30 tests with three demo-dependent tests skipped. All 33 passed with the original demo file. Customer tests cover navigation, the live feed, multilingual search, category filtering, image fallback, empty and error states, and 200% text scale. The farmer dashboard regression tests also passed.
- Built the debug APK with the original demo data through Gradle after the Windows batch command exceeded its length limit. Installed the update in place over wireless ADB. The existing customer session opened successfully.
- Compared the final 720 × 1640 customer capture with the approved farmer capture. The shared wallpaper, header, cards, banner layout and bottom navigation match. The customer layout adds search, category chips, featured listings and a shopper illustration. Moved View All to the right and aligned currency formatting with Daily Market Prices after the first handset comparison.
- The final capture is .dart_tool/govihub-customer-redmi.png. It shows the signed-in profile greeting and a real listing with the agricultural photo fallback. Android denied automated touch input. Manual visual approval, a handset interaction pass and a check with a listing that has a saved photo are pending.

## Accessible Daily Market Prices

- Combined the Compare and By Date designs using the existing Paddy Fields background. Comparison cards show the two latest reported prices with larger text and a change indicator. The detail screen uses a newest-first list of up to seven real reports with a highlighted latest row. This replaces the chart so farmers can read dates and amounts directly.
- Comparison uses observations from the same product, market, district, source, price type and unit. A skipped reporting day stays skipped. Range changes use the midpoint, an unchanged price has a neutral label, and a missing previous price shows an unavailable message.
- Kept market and category filters, Wholesale and Retail, multilingual catalog search, cache and demo labels, and the existing Add Product reference. Added four generated 320 px transparent illustrations keyed to the catalog. The farmer preview uses smaller thumbnails and opens the same product history without changing the other dashboard sections.
- Flutter dependency resolution, formatting and localization generation succeeded. Analysis reported no issues. The standard suite passed 35 tests with three demo-dependent tests skipped. All 38 passed with the original Dambulla demo. Tests cover the expected prices and changes, the market and type filters, non-consecutive dates, seven observations, single-report history, unchanged prices, photo fallback, and English, Sinhala and Tamil layouts at 200% text. Farmer dashboard navigation and manual selling-price editing also passed automated checks.
- The debug APK built with the original demo values through the Gradle Java wrapper because the Android demo exceeds the Windows batch command limit. Wireless ADB installed the APK in place. Android reported GoviHub as the resumed activity, and the Farmer Dashboard capture showed the dated Dambulla prices and all four thumbnails.
- The project owner confirmed the Wholesale and Retail controls were visible on the Redmi. Android blocked automated taps, and the ADB captures did not show the Compare or By Date views. Separate 720 x 1640 Flutter widget renders were compared with the reference for both screens. The comparison keeps the search box and sorts products by name. The history keeps the selected market and price type visible, with the official report available under an expandable section.

## Paddy Fields authentication and marketplace

- Reused the Paddy Fields background, leaf branding, original portraits, and rounded card styles across splash, onboarding, role selection, sign-in, registration, phone verification, and profile forms. Phone verification shows a masked number and a six-digit input with paste and autofill. The existing sign-in, session recovery, and verification flows back these screens.
- Added responsive marketplace cards, draft filters with Apply and Reset, category chips, and localized LKR and unit formatting. Product details use a stock-aware purchase action and expandable public farmer ratings. Matching uses the existing filters and calculations.
- Grouped the Add and Edit Product fields into photo, information, price and quantity, and location cards. The camera flow and market reference still use their existing implementations. My Products offers search, availability filters, and a confirmation dialog before archiving. The purchase form validates quantities and displays a total for a valid amount.
- Updated the English, Sinhala, and Tamil localization resources. Focused authentication tests passed before continuing marketplace work.
- Dependency resolution succeeded. The final Flutter analyzer reported zero diagnostics. The standard suite passed 47 tests with three demo-dependent skips. All 50 tests passed with the original GoviHub demo. Coverage includes category and availability filters, quantity and stock validation, archive confirmation, large text in three languages, price-only edits, image preservation, and dashboard regressions.
- Pending Redmi 14C checks include the sign-in and OTP flow, keyboard layout, live marketplace navigation, camera capture and retake, and product management and purchase request screens. Device and APK verification were deferred for this phase.

### Purchase requests, notifications, trust and profiles redesign

- Purchase request checkpoint. Three focused widget tests passed for status filtering, role-specific routes and actions, confirmation and duplicate submission handling.
- Notifications checkpoint. Farmer and customer pages use shared status styling, read/unread filtering and local-date grouping. The existing read update remains independent of detail navigation.
- Ratings, reviews and reports checkpoint. Added real rating summaries, expandable comments, localized rating selections and a scrollable report form. Existing authorization and write services remain in use.
- Profiles checkpoint. Owner profiles and edits distinguish role-specific information and navigation. Public profiles show public fields and available listings scoped to the farmer. Edit and logout actions ask for confirmation where applicable.
- Settings checkpoint. Language uses the existing saved preference. FAQs describe supported flows. About links the project purpose to implemented features.
- Flutter dependency resolution completed. The final analyzer found no issues after 13 brace diagnostics were fixed. The standard test suite passed 67 tests and skipped three demo-only cases. The suite includes 20 new widget tests, with narrow-screen settings layouts checked in English, Sinhala and Tamil at 200% text size.
- All 70 tests passed with GoviHub_demo.json. The demo tests verified the historical price snapshot, reported dates, price trends and manual selling-price editing. Git diff whitespace verification passed.
- Android installation and visual testing are pending on the Redmi 14C.

### Phase 6 dark mode

- Recovered the unfinished appearance preference service and dark palette. Connected the preference to the root MaterialApp and added the translated Settings picker.
- Reused the Paddy Fields image with a dark green overlay. Updated shared surfaces, input fields and semantic indicators, plus the custom colors on the dashboards, market prices and camera controls.
- All 10 focused appearance tests passed. They cover the saved preference, live switching on the same route, system brightness changes, both dashboards, product cards and login in both themes, and the picker at 200% text size in English, Sinhala and Tamil.
- Dependency resolution and translation generation succeeded. Flutter analysis reported zero diagnostics. The standard suite passed 78 tests with three demo-only skips, including a check that rising and falling price labels retain at least 4.5:1 text contrast in Dark Mode.
- The demo-enabled suite passed all 81 tests. Git diff whitespace verification passed. On the Redmi 14C, cold launch, system theme switching, keyboard contrast, camera preview and signed-in navigation still need physical verification.
