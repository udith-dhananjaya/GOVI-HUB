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
