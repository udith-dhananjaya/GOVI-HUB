# GoviHub UI redesign guide

The request, notification, trust, profile and settings screens reuse the approved Paddy Fields background. GoviHubScaffold supplies the branded header. GoviHubScroll and GoviHubCard provide spacing and white surfaces that grow with translated text. Existing dashboards and marketplace entry points still use their established routes.

| Area | Source | How to reach it |
| --- | --- | --- |
| Purchase requests | lib/screen/request_widgets.dart | Farmer Manage Requests or customer My Requests, then View Details |
| Notifications | lib/screen/request_notifications.dart | Role-specific notification shortcut or Settings |
| Ratings and reports | lib/screen/ratings_reviews.dart, rate_farmer.dart and trust_widgets.dart | Farmer ratings, eligible completed customer request, or Report on a supported screen |
| Profiles | lib/screen/profile_widgets.dart and farmer_details.dart | Own profile, Edit Profile, or the public farmer link |
| Settings and support | lib/screen/settings_screen.dart, language_settings_screen.dart, help_support.dart and about_screen.dart | Settings, then a section link |
| Translations | lib/l10n/app_en.arb, app_si.arb and app_ta.arb | Settings → Language |
| Widget tests | test/remaining_ui_test.dart and test/appearance_test.dart | Run with the standard Flutter suite |

## What to explain in a viva

- A request card uses the quantity, unit and unit price saved when the request was sent. The current listing is used for its photo and, in details, its category. The detail timeline uses the stored request state and available dates. Accepting still deducts stock in the existing Firestore transaction. Farmers can reject pending requests or complete accepted requests. Customers can cancel pending requests.
- The notification screen groups the existing records by local calendar day. The Unread filter runs in memory. The notification opens the appropriate role's detail route even when saving the read flag fails.
- The farmer's rating average and distribution come from review records. Review eligibility requires a completed request belonging to the signed-in customer. Firestore still enforces one review per request. The report form uses the existing reason field.
- The profile form starts from the saved values and keeps the verified sign-in identifier read-only. Unsaved changes trigger confirmation. The public farmer page reads the separate public profile and available listings for that farmer. Customer names and contact information on request details depend on what the existing access rules permit.
- The language screen uses the existing app-level locale callback and LanguageService. The choice is stored in the same preference. Logout invokes the same session-clearing callback after confirmation. About uses the configured 1.0.0 release name as the fallback for builds that do not provide a version.
- Text, status icons and visible labels communicate state together. Scrollable content and wrapping controls allow the interface to grow at larger text sizes.

## Appearance and dark mode

Settings → Appearance offers Light Mode, Dark Mode and System Default. The radio indicator shows the saved choice. System Default follows the device brightness, including changes while the app is open.

- `lib/services/appearance_service.dart` saves the mode name in SharedPreferences under `govihub_theme_mode`. The default is System Default. Startup loads the preference before Flutter renders the first screen.
- `lib/main.dart` passes the choice to the existing MaterialApp. Selecting a theme updates that MaterialApp while the navigator, opened routes and authentication state stay in place.
- `lib/widgets/govihub_theme.dart` defines the light and dark Material themes and semantic colors. Material controls inherit the theme. Custom cards, price changes and status indicators use the same shared palette.
- `lib/widgets/app_background.dart` draws the existing Paddy Fields image at the same aspect ratio and position in both modes. A dark green layer dims the image behind the content in Dark Mode. Product photography and the camera preview keep their original colors.

## Verification

See [PROJECT_PROGRESS.md](PROJECT_PROGRESS.md) for automated results. Widget tests use controlled data and preference storage. Server-side authorization and concurrent stock updates require separate integration verification against an appropriate test environment.

## Redmi 14C checklist

1. Open both role-specific dashboards and follow their request, notification and profile links.
2. Check request totals and status changes using test accounts and listings. Check stock after acceptance and try opening a read and an unread notification.
3. Review a completed request once, check duplicate feedback, and try a report using test data.
4. Open an owner profile and public farmer profile. Confirm the intended fields are visible and check save, discard and logout navigation.
5. Switch among English, Sinhala and Tamil, restart, and check that the language persists. Repeat with large system text and the keyboard open.
6. Open Daily Market Prices with the debug demo configuration and check the historical date and Demo Data label.
7. Switch between the three Appearance modes while a session is active. Restart the app and check the saved mode. With System Default active, switch the phone between light and dark. Check the status bar, camera preview, market price trends and large-text dialog on the handset.
