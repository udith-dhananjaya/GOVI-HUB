# GoviHub

GoviHub is a Flutter Android marketplace for Sri Lankan farmers and customers. Farmers list available produce. Customers find products by quantity, unit price, and preferred district, then send purchase requests. The app supports English, Sinhala, and Tamil.

## Features

- Farmer phone verification and customer email/password sign-in. Existing email/password users sign in with their original credentials.
- Farmer product management with prices in LKR, measured quantities, district, and availability. Confirmed deletion archives a listing and preserves its purchase history.
- Customer browsing, search, filters, and matching with estimated totals.
- Purchase requests with pending, accepted, rejected, cancelled, and completed states. Acceptance reserves stock in a Firestore transaction.
- Purchase-based reviews, private abuse reports, profiles, and in-app request notifications.

## Stack and setup

The Android app uses Flutter, Dart, Firebase Authentication, Cloud Firestore, and SharedPreferences. The repository excludes local credentials and generated build outputs.

1. Install a compatible Flutter SDK. This project currently uses Flutter 3.50.2 and Dart 3.14.2.
2. Place the Firebase Android configuration for `com.example.govihub` at `android/app/google-services.json`. Keep this file local.
3. In Firebase Console → Authentication → Sign-in method, confirm Email/Password is enabled and enable Phone when authorized.
4. In Authentication → Settings → SMS region policy, allow Sri Lanka for live SMS. Real verification SMS requires Blaze billing. For a no-SMS development check, configure a fictional number under Phone numbers for testing. Add SHA-1 and SHA-256 for the Android signing certificate in Project settings → General → Your apps. The Android Gradle `signingReport` task prints the fingerprints.
5. Provision Cloud Firestore if the intended Firebase project needs it. Review `firestore.rules` and obtain approval before publishing or replacing live rules.
6. Pair the physical Android phone with Wireless Debugging, then run the following from the project root.

```powershell
flutter pub get
flutter devices
flutter run -d <wireless-device-id>
```

The farmer’s optional email is contact information. It does not create an email sign-in method. Existing farmers with an email/password account can continue to use that sign-in method.

Product image upload is pending because the current Firebase project has Cloud billing disabled. Firebase requires the Blaze plan for Cloud Storage. [Android phone setup](https://firebase.google.com/docs/auth/android/phone-auth) · [Storage requirements](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024)

## Firestore

| Collection | Data and access |
|---|---|
| `users/{uid}` | Owner-only profile and role. Reads accept the legacy `name` field. New profiles also use `fullName`. Authentication secrets stay in Firebase Auth. |
| `farmerProfiles/{uid}` | Farmer name, district, and description for the marketplace. Private contact fields stay in `users`. |
| `products/{id}` | Farmer-owned listing. Unit price is stored in LKR cents. Quantity is stored in thousandths of the selected unit. |
| `purchaseRequests/{id}` | Participant-only purchase requests with a price, quantity, unit, and status snapshot. |
| `requestNotifications/{requestId_status}` | Recipient-only request events. The recipient can record when they read an event. |
| `reviews/{requestId}` | One rating and comment per completed purchase. The review document contains no customer UID. |
| `reports/{id}` | Authenticated reports. Client read access is denied. Project administrators can review them through their authorized tools. |

## Testing

```powershell
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub --concurrency=1
flutter devices
```

The automated tests cover onboarding and role selection, persisted localization, protection of dashboard navigation, Sri Lankan number formatting, legacy profiles, matching, and price totals. The local Firestore rules were compiled through Firebase's validation API and exercised with synthetic permission cases.

On an approved test Firebase project, test both authentication methods and restart/logout. Create a product as a farmer, request it as a customer, and verify that competing requests cannot reserve more stock than is available. Complete a request and confirm that only the original customer can review it once. Confirm that notifications are visible only to their recipient. [Firebase rules validation API](https://firebase.google.com/docs/reference/rules/rest/v1/projects/test)

## Progress

- [x] Android baseline repaired and launched over wireless debugging
- [x] Firebase Authentication and Firestore marketplace flows implemented in the app
- [x] Firestore rules validated without publishing
- [ ] Complete Firebase Console phone setup and obtain approval to publish rules
- [ ] Complete end-to-end testing with authorized farmer and customer accounts
- [ ] Verify Storage availability and add product image upload when approved
- [ ] Connect the GitHub remote after the owner supplies its URL
