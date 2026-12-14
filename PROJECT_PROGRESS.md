# GoviHub project progress

| Phase | Status and files |
|---|---|
| 1. Project repair | Verified the Android Firebase client and build configuration. Replaced the counter template in `test/widget_test.dart`. Dependency resolution succeeded. Baseline analysis reported 45 deprecation notices and no errors. Three widget tests passed. The baseline APK installed over wireless debugging, rendered, and became the foreground activity. |
| 2. Authentication | Added `auth_service.dart`, `user_profile_service.dart`, phone verification and session screens, revised registration and login, and protected dashboard routing. Preserved existing email/password login and the legacy profile name. Supports missing-profile recovery and Firebase sign-out. |
| 3. Farmer products | Connected product add, edit, list, details, and confirmed removal through `product_service.dart` and the existing farmer routes. Removed listings are archived to preserve order history. Image upload is pending a configured Storage bucket and billing authorization. |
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

## Integrated verification

- Flutter analysis reported zero errors and warnings, with 50 SDK deprecation notices.
- All eight Flutter tests passed. They cover both role selections, saved Tamil locale, signed-out route protection, Sri Lankan mobile validation, legacy profiles, matching, and fixed-precision totals.
- The final debug APK built and installed on Android 16 over Wireless Debugging. The existing farmer session restored and the dashboard rendered with live Firestore reads. Android blocked automated taps, so deeper on-device interaction requires a manual pass. No Firebase records were created or changed during the device check.
- Firebase's syntax check reported zero rules issues. All eight synthetic permissions checks passed.
- The application and tests were committed locally as c7bba4c. The restored Google Services JSON is ignored.

## Firebase configuration and pending verification

- Email/Password is enabled in the Firebase project. A read-only Console configuration check showed that Phone is disabled and Sri Lanka is excluded by the current SMS policy.
- Firebase has no SHA-1 or SHA-256 certificates registered for the Android app. Add the debug fingerprints and enable Phone to verify the flow with a configured fictional test number. Live SMS also needs Sri Lanka in the SMS policy and Blaze billing.
- Review and authorize publication of the local rules before end-to-end Firestore tests. Fresh sign-in, OTP, stock contention, request transitions, and interrupted registration need authorized test accounts.
- Cloud billing is disabled. Product image upload and real SMS are pending Blaze approval. No billing, Storage, or Auth settings were changed.
- The owner authorized publication to udith-dhananjaya/GOVI-HUB. Git history combines the original GitHub README commit with the two local implementation commits.

## Next development task

Validate the complete farmer-to-customer workflow on the wireless device with authorized Firebase test accounts. Verify both sign-in paths, product creation, two competing requests, a fulfilled order, its customer review, and notification access.
