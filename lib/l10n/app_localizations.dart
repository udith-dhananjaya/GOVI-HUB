import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('si'),
    Locale('ta'),
  ];

  /// No description provided for @farmerRequestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Request to purchase'**
  String get farmerRequestSubtitle;

  /// No description provided for @marketUnavailableHint.
  ///
  /// In en, this message translates to:
  /// **'Check back for new market reports.'**
  String get marketUnavailableHint;

  /// No description provided for @marketDemoData.
  ///
  /// In en, this message translates to:
  /// **'Demo Data'**
  String get marketDemoData;

  /// No description provided for @farmerWelcomeNamed.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String farmerWelcomeNamed(String name);

  /// No description provided for @farmerDashboardDescription.
  ///
  /// In en, this message translates to:
  /// **'Check market prices, manage your produce listings, and review purchase requests.'**
  String get farmerDashboardDescription;

  /// No description provided for @dailyMarketPrices.
  ///
  /// In en, this message translates to:
  /// **'Daily Market Prices'**
  String get dailyMarketPrices;

  /// No description provided for @marketWholesale.
  ///
  /// In en, this message translates to:
  /// **'Wholesale Price'**
  String get marketWholesale;

  /// No description provided for @marketRetail.
  ///
  /// In en, this message translates to:
  /// **'Retail Price'**
  String get marketRetail;

  /// No description provided for @marketPreviousPrice.
  ///
  /// In en, this message translates to:
  /// **'Previous Price'**
  String get marketPreviousPrice;

  /// No description provided for @marketPriceIncrease.
  ///
  /// In en, this message translates to:
  /// **'Price Increase'**
  String get marketPriceIncrease;

  /// No description provided for @marketPriceDecrease.
  ///
  /// In en, this message translates to:
  /// **'Price Decrease'**
  String get marketPriceDecrease;

  /// No description provided for @marketNoChange.
  ///
  /// In en, this message translates to:
  /// **'No Change'**
  String get marketNoChange;

  /// No description provided for @marketLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get marketLastUpdated;

  /// No description provided for @marketLabel.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get marketLabel;

  /// No description provided for @viewAllPrices.
  ///
  /// In en, this message translates to:
  /// **'View All Prices'**
  String get viewAllPrices;

  /// No description provided for @marketPriceHistory.
  ///
  /// In en, this message translates to:
  /// **'Price History'**
  String get marketPriceHistory;

  /// No description provided for @marketReferencePrice.
  ///
  /// In en, this message translates to:
  /// **'Market Reference Price'**
  String get marketReferencePrice;

  /// No description provided for @marketSellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Your Selling Price'**
  String get marketSellingPrice;

  /// No description provided for @marketUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Prices Currently Unavailable'**
  String get marketUnavailable;

  /// No description provided for @marketAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get marketAllCategories;

  /// No description provided for @marketAllMarkets.
  ///
  /// In en, this message translates to:
  /// **'All markets'**
  String get marketAllMarkets;

  /// No description provided for @marketAllKinds.
  ///
  /// In en, this message translates to:
  /// **'All price types'**
  String get marketAllKinds;

  /// No description provided for @marketPriceType.
  ///
  /// In en, this message translates to:
  /// **'Price type'**
  String get marketPriceType;

  /// No description provided for @marketSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by product name'**
  String get marketSearch;

  /// No description provided for @marketReported.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get marketReported;

  /// No description provided for @marketPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get marketPublished;

  /// No description provided for @marketSource.
  ///
  /// In en, this message translates to:
  /// **'Official source'**
  String get marketSource;

  /// No description provided for @marketCached.
  ///
  /// In en, this message translates to:
  /// **'Offline · Showing saved prices'**
  String get marketCached;

  /// No description provided for @marketStale.
  ///
  /// In en, this message translates to:
  /// **'Earlier report'**
  String get marketStale;

  /// No description provided for @marketLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load market prices.'**
  String get marketLoadError;

  /// No description provided for @marketRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get marketRetry;

  /// No description provided for @marketNoResults.
  ///
  /// In en, this message translates to:
  /// **'No prices match these filters.'**
  String get marketNoResults;

  /// No description provided for @marketCurrentPrice.
  ///
  /// In en, this message translates to:
  /// **'Latest Reported Price'**
  String get marketCurrentPrice;

  /// No description provided for @marketNoPrevious.
  ///
  /// In en, this message translates to:
  /// **'No comparable previous price'**
  String get marketNoPrevious;

  /// No description provided for @marketWholesaleTab.
  ///
  /// In en, this message translates to:
  /// **'Wholesale'**
  String get marketWholesaleTab;

  /// No description provided for @marketRetailTab.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get marketRetailTab;

  /// No description provided for @marketDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get marketDate;

  /// No description provided for @marketPricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Price per {unit}'**
  String marketPricePerUnit(String unit);

  /// No description provided for @marketPerUnit.
  ///
  /// In en, this message translates to:
  /// **'per {unit}'**
  String marketPerUnit(String unit);

  /// No description provided for @marketRupees.
  ///
  /// In en, this message translates to:
  /// **'Rs. {amount}'**
  String marketRupees(String amount);

  /// No description provided for @marketUpBy.
  ///
  /// In en, this message translates to:
  /// **'Up {amount}'**
  String marketUpBy(String amount);

  /// No description provided for @marketDownBy.
  ///
  /// In en, this message translates to:
  /// **'Down {amount}'**
  String marketDownBy(String amount);

  /// No description provided for @marketPreviousUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Previous price unavailable'**
  String get marketPreviousUnavailable;

  /// No description provided for @marketPreviousProduct.
  ///
  /// In en, this message translates to:
  /// **'Previous product'**
  String get marketPreviousProduct;

  /// No description provided for @marketNextProduct.
  ///
  /// In en, this message translates to:
  /// **'Next product'**
  String get marketNextProduct;

  /// No description provided for @marketUnitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get marketUnitKg;

  /// No description provided for @marketUnitGram.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get marketUnitGram;

  /// No description provided for @marketUnitLitre.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get marketUnitLitre;

  /// No description provided for @marketUnitPiece.
  ///
  /// In en, this message translates to:
  /// **'each'**
  String get marketUnitPiece;

  /// No description provided for @marketLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading market prices…'**
  String get marketLoading;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Fresh from Sri Lankan farms.'**
  String get splashTagline;

  /// No description provided for @roleWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'How would you like to use GoviHub?'**
  String get roleWelcomeTitle;

  /// No description provided for @roleFarmerDescription.
  ///
  /// In en, this message translates to:
  /// **'Sell your harvest and manage your products.'**
  String get roleFarmerDescription;

  /// No description provided for @roleCustomerDescription.
  ///
  /// In en, this message translates to:
  /// **'Find fresh produce from local farmers.'**
  String get roleCustomerDescription;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @continueToAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to your GoviHub account.'**
  String get continueToAccount;

  /// No description provided for @contactDetails.
  ///
  /// In en, this message translates to:
  /// **'Contact details'**
  String get contactDetails;

  /// No description provided for @accountSecurity.
  ///
  /// In en, this message translates to:
  /// **'Secure your account'**
  String get accountSecurity;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @otpEntryHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your SMS.'**
  String get otpEntryHint;

  /// No description provided for @changePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Change phone number'**
  String get changePhoneNumber;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveAndContinue;

  /// No description provided for @onboardingProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 3'**
  String onboardingProgress(int step);

  /// No description provided for @marketFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get marketFilters;

  /// No description provided for @applyMarketFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyMarketFilters;

  /// No description provided for @resetMarketFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get resetMarketFilters;

  /// No description provided for @activeMarketFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters applied'**
  String get activeMarketFilters;

  /// No description provided for @marketProductInfo.
  ///
  /// In en, this message translates to:
  /// **'Product information'**
  String get marketProductInfo;

  /// No description provided for @marketPriceQuantity.
  ///
  /// In en, this message translates to:
  /// **'Price and quantity'**
  String get marketPriceQuantity;

  /// No description provided for @findMatches.
  ///
  /// In en, this message translates to:
  /// **'Find matches'**
  String get findMatches;

  /// No description provided for @matchesHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter a product, your budget per unit, and the quantity you need.'**
  String get matchesHelp;

  /// No description provided for @noProductMatches.
  ///
  /// In en, this message translates to:
  /// **'No products match your filters.'**
  String get noProductMatches;

  /// No description provided for @purchaseMessage.
  ///
  /// In en, this message translates to:
  /// **'Message to the farmer (optional)'**
  String get purchaseMessage;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @productSaved.
  ///
  /// In en, this message translates to:
  /// **'Product saved'**
  String get productSaved;

  /// No description provided for @chooseDistrict.
  ///
  /// In en, this message translates to:
  /// **'Any district'**
  String get chooseDistrict;

  /// No description provided for @manageRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage requests'**
  String get manageRequestTitle;

  /// No description provided for @allItems.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allItems;

  /// No description provided for @noFilteredRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests match this status.'**
  String get noFilteredRequests;

  /// No description provided for @confirmRequestAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm this change to the request.'**
  String get confirmRequestAction;

  /// No description provided for @requestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Request submitted'**
  String get requestSubmitted;

  /// No description provided for @updatedOn.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get updatedOn;

  /// No description provided for @todayGroup.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayGroup;

  /// No description provided for @yesterdayGroup.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterdayGroup;

  /// No description provided for @earlierGroup.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlierGroup;

  /// No description provided for @noUnread.
  ///
  /// In en, this message translates to:
  /// **'No unread notifications.'**
  String get noUnread;

  /// No description provided for @ratingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose a rating'**
  String get ratingPrompt;

  /// No description provided for @ratingVeryPoor.
  ///
  /// In en, this message translates to:
  /// **'Very poor'**
  String get ratingVeryPoor;

  /// No description provided for @ratingPoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get ratingPoor;

  /// No description provided for @ratingFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get ratingFair;

  /// No description provided for @ratingGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get ratingGood;

  /// No description provided for @ratingExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get ratingExcellent;

  /// No description provided for @reviewSaved.
  ///
  /// In en, this message translates to:
  /// **'Review submitted.'**
  String get reviewSaved;

  /// No description provided for @reviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This request is not eligible for a review.'**
  String get reviewUnavailable;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get submitReport;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @savedProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile changes saved.'**
  String get savedProfile;

  /// No description provided for @discardProfileChanges.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving your changes?'**
  String get discardProfileChanges;

  /// No description provided for @leavePage.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leavePage;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out of GoviHub?'**
  String get confirmLogout;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @sessionSection.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get sessionSection;

  /// No description provided for @appPurpose.
  ///
  /// In en, this message translates to:
  /// **'GoviHub connects Sri Lankan farmers directly with customers, helps farmers reach more buyers, and supports informed pricing decisions.'**
  String get appPurpose;

  /// No description provided for @helpAccountGuide.
  ///
  /// In en, this message translates to:
  /// **'Choose Farmer to register with a Sri Lankan mobile number and verify the SMS code. Choose Customer to register with an email and password.'**
  String get helpAccountGuide;

  /// No description provided for @helpListingGuide.
  ///
  /// In en, this message translates to:
  /// **'Open Add New Product and take a photo with the in-app camera. To update price or stock, open My Products and edit the listing.'**
  String get helpListingGuide;

  /// No description provided for @helpBrowseGuide.
  ///
  /// In en, this message translates to:
  /// **'Search by product name or apply filters in Browse Products. In Match Products, enter the product name, maximum unit price and quantity in the selected unit.'**
  String get helpBrowseGuide;

  /// No description provided for @helpRequestGuide.
  ///
  /// In en, this message translates to:
  /// **'Open an available listing to send a request. Farmers can accept or reject pending requests and mark accepted requests complete. Customers can cancel a pending request.'**
  String get helpRequestGuide;

  /// No description provided for @helpTrustGuide.
  ///
  /// In en, this message translates to:
  /// **'A customer can review a farmer once per completed request. Use Report on a product, public profile, or request details to describe a problem.'**
  String get helpTrustGuide;

  /// No description provided for @helpMarketGuide.
  ///
  /// In en, this message translates to:
  /// **'Open Daily Market Prices from the farmer dashboard. Demo Data shows historical reports for demonstration. Check the displayed reporting date.'**
  String get helpMarketGuide;

  /// No description provided for @helpSettingsGuide.
  ///
  /// In en, this message translates to:
  /// **'Use Settings to change the language. Open your profile to edit your details, or select Logout and confirm to sign out.'**
  String get helpSettingsGuide;

  /// No description provided for @appVersionText.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersionText(String version);

  /// No description provided for @requestCountText.
  ///
  /// In en, this message translates to:
  /// **'Requests: {count}'**
  String requestCountText(int count);

  /// No description provided for @starsLabelText.
  ///
  /// In en, this message translates to:
  /// **'{count} out of 5 stars'**
  String starsLabelText(int count);

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'GoviHub'**
  String get appTitle;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to GoviHub'**
  String get welcome;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @sinhala.
  ///
  /// In en, this message translates to:
  /// **'Sinhala'**
  String get sinhala;

  /// No description provided for @tamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get tamil;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @takeProductPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Product Photo'**
  String get takeProductPhoto;

  /// No description provided for @capturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Photo'**
  String get capturePhoto;

  /// No description provided for @photoPreview.
  ///
  /// In en, this message translates to:
  /// **'Product photo preview'**
  String get photoPreview;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake Photo'**
  String get retakePhoto;

  /// No description provided for @confirmPhoto.
  ///
  /// In en, this message translates to:
  /// **'Confirm Photo'**
  String get confirmPhoto;

  /// No description provided for @retryCamera.
  ///
  /// In en, this message translates to:
  /// **'Retry Camera'**
  String get retryCamera;

  /// No description provided for @flashAuto.
  ///
  /// In en, this message translates to:
  /// **'Flash automatic'**
  String get flashAuto;

  /// No description provided for @flashOff.
  ///
  /// In en, this message translates to:
  /// **'Flash off'**
  String get flashOff;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is unavailable. Allow camera access in your device settings, then try again.'**
  String get cameraPermissionDenied;

  /// No description provided for @cameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera or process the photo. Please try again.'**
  String get cameraFailed;

  /// No description provided for @photoRequired.
  ///
  /// In en, this message translates to:
  /// **'Take a product photo before saving.'**
  String get photoRequired;

  /// No description provided for @photoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the product photo. Please try again.'**
  String get photoUploadFailed;

  /// No description provided for @photoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Product photo unavailable'**
  String get photoUnavailable;

  /// No description provided for @productPhotoInstructions.
  ///
  /// In en, this message translates to:
  /// **'Take a current photo of the actual product you are listing.'**
  String get productPhotoInstructions;

  /// No description provided for @cameraCaptured.
  ///
  /// In en, this message translates to:
  /// **'Camera captured'**
  String get cameraCaptured;

  /// No description provided for @reportedCaptureTime.
  ///
  /// In en, this message translates to:
  /// **'Reported capture time: {dateTime}'**
  String reportedCaptureTime(String dateTime);

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @farmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmer;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @chooseRole.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Role'**
  String get chooseRole;

  /// No description provided for @farmerDashboard.
  ///
  /// In en, this message translates to:
  /// **'Farmer Dashboard'**
  String get farmerDashboard;

  /// No description provided for @customerDashboard.
  ///
  /// In en, this message translates to:
  /// **'Customer Dashboard'**
  String get customerDashboard;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add New Product'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProduct;

  /// No description provided for @updateProduct.
  ///
  /// In en, this message translates to:
  /// **'Update Product'**
  String get updateProduct;

  /// No description provided for @myProducts.
  ///
  /// In en, this message translates to:
  /// **'My Products'**
  String get myProducts;

  /// No description provided for @manageProducts.
  ///
  /// In en, this message translates to:
  /// **'Manage Products'**
  String get manageProducts;

  /// No description provided for @purchaseRequests.
  ///
  /// In en, this message translates to:
  /// **'Purchase Requests'**
  String get purchaseRequests;

  /// No description provided for @ratingsReviews.
  ///
  /// In en, this message translates to:
  /// **'Ratings & Reviews'**
  String get ratingsReviews;

  /// No description provided for @browseProducts.
  ///
  /// In en, this message translates to:
  /// **'Browse Products'**
  String get browseProducts;

  /// No description provided for @myRequests.
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get myRequests;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @availability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get availability;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productName;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @farmerDetails.
  ///
  /// In en, this message translates to:
  /// **'Farmer Details'**
  String get farmerDetails;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Purchase Request'**
  String get sendRequest;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About GoviHub'**
  String get about;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// No description provided for @chooseYourLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Language'**
  String get chooseYourLanguage;

  /// No description provided for @languageDescription.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language for GoviHub.'**
  String get languageDescription;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect directly with farmers and buy fresh products.'**
  String get welcomeDescription;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get noProducts;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests available'**
  String get noRequests;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @rateFarmer.
  ///
  /// In en, this message translates to:
  /// **'Rate Farmer'**
  String get rateFarmer;

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'Write a Review'**
  String get writeReview;

  /// No description provided for @totalProducts.
  ///
  /// In en, this message translates to:
  /// **'Total Products'**
  String get totalProducts;

  /// No description provided for @totalRequests.
  ///
  /// In en, this message translates to:
  /// **'Total Requests'**
  String get totalRequests;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Welcome to GoviHub'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDescription1.
  ///
  /// In en, this message translates to:
  /// **'Connect with farmers and discover fresh agricultural products.'**
  String get onboardingDescription1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Fresh Products Directly'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDescription2.
  ///
  /// In en, this message translates to:
  /// **'Explore fresh products directly from local farmers without unnecessary intermediaries.'**
  String get onboardingDescription2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Grow Together'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDescription3.
  ///
  /// In en, this message translates to:
  /// **'Build trusted connections between farmers and customers.'**
  String get onboardingDescription3;

  /// No description provided for @farmerWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Farmer!'**
  String get farmerWelcome;

  /// No description provided for @customerWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get customerWelcome;

  /// No description provided for @customerWelcomeNamed.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String customerWelcomeNamed(String name);

  /// No description provided for @customerDashboardDescription.
  ///
  /// In en, this message translates to:
  /// **'Discover fresh products and connect directly with local farmers.'**
  String get customerDashboardDescription;

  /// No description provided for @customerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search fresh products...'**
  String get customerSearchHint;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @allProducts.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allProducts;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @recentRequests.
  ///
  /// In en, this message translates to:
  /// **'Recent Requests'**
  String get recentRequests;

  /// No description provided for @featuredProducts.
  ///
  /// In en, this message translates to:
  /// **'Featured Products'**
  String get featuredProducts;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @perKg.
  ///
  /// In en, this message translates to:
  /// **'per kg'**
  String get perKg;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get searchProducts;

  /// No description provided for @requestDate.
  ///
  /// In en, this message translates to:
  /// **'Request Date'**
  String get requestDate;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @verifiedFarmer.
  ///
  /// In en, this message translates to:
  /// **'Verified Farmer'**
  String get verifiedFarmer;

  /// No description provided for @emailSupport.
  ///
  /// In en, this message translates to:
  /// **'Email Support'**
  String get emailSupport;

  /// No description provided for @phoneSupport.
  ///
  /// In en, this message translates to:
  /// **'Phone Support'**
  String get phoneSupport;

  /// No description provided for @workingHours.
  ///
  /// In en, this message translates to:
  /// **'Working Hours'**
  String get workingHours;

  /// No description provided for @faq.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get faq;

  /// No description provided for @accountQuestion.
  ///
  /// In en, this message translates to:
  /// **'How can I create an account?'**
  String get accountQuestion;

  /// No description provided for @accountAnswer.
  ///
  /// In en, this message translates to:
  /// **'Select Register and enter your details.'**
  String get accountAnswer;

  /// No description provided for @contactFarmerQuestion.
  ///
  /// In en, this message translates to:
  /// **'How can I contact a farmer?'**
  String get contactFarmerQuestion;

  /// No description provided for @contactFarmerAnswer.
  ///
  /// In en, this message translates to:
  /// **'Open a product and send a purchase request.'**
  String get contactFarmerAnswer;

  /// No description provided for @onlinePaymentQuestion.
  ///
  /// In en, this message translates to:
  /// **'Can I pay online?'**
  String get onlinePaymentQuestion;

  /// No description provided for @onlinePaymentAnswer.
  ///
  /// In en, this message translates to:
  /// **'Online payments are not supported in this version of GoviHub.'**
  String get onlinePaymentAnswer;

  /// No description provided for @aboutGoviHub.
  ///
  /// In en, this message translates to:
  /// **'About GoviHub'**
  String get aboutGoviHub;

  /// No description provided for @connectingFarmers.
  ///
  /// In en, this message translates to:
  /// **'Connecting Farmers & Customers'**
  String get connectingFarmers;

  /// No description provided for @directMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Direct Marketplace'**
  String get directMarketplace;

  /// No description provided for @directMarketplaceDescription.
  ///
  /// In en, this message translates to:
  /// **'Farmers can list their agricultural products.'**
  String get directMarketplaceDescription;

  /// No description provided for @purchaseRequestsDescription.
  ///
  /// In en, this message translates to:
  /// **'Customers can send requests directly to farmers.'**
  String get purchaseRequestsDescription;

  /// No description provided for @ratingsReviewsDescription.
  ///
  /// In en, this message translates to:
  /// **'Customers can rate farmers and share feedback.'**
  String get ratingsReviewsDescription;

  /// No description provided for @availabilityUpdates.
  ///
  /// In en, this message translates to:
  /// **'Availability Updates'**
  String get availabilityUpdates;

  /// No description provided for @availabilityUpdatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Farmers can update product quantities and availability.'**
  String get availabilityUpdatesDescription;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Purchase request sent successfully'**
  String get requestSent;

  /// No description provided for @selectRating.
  ///
  /// In en, this message translates to:
  /// **'Please select a rating'**
  String get selectRating;

  /// No description provided for @fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields'**
  String get fillAllFields;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @registrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration completed'**
  String get registrationSuccess;

  /// No description provided for @sendSms.
  ///
  /// In en, this message translates to:
  /// **'Send SMS code'**
  String get sendSms;

  /// No description provided for @resendSms.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendSms;

  /// No description provided for @smsCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get smsCode;

  /// No description provided for @verifyPhone.
  ///
  /// In en, this message translates to:
  /// **'Verify phone'**
  String get verifyPhone;

  /// No description provided for @validMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Sri Lankan mobile number'**
  String get validMobile;

  /// No description provided for @validEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get validEmail;

  /// No description provided for @incorrectCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password'**
  String get incorrectCredentials;

  /// No description provided for @invalidSms.
  ///
  /// In en, this message translates to:
  /// **'The SMS code is incorrect'**
  String get invalidSms;

  /// No description provided for @expiredSms.
  ///
  /// In en, this message translates to:
  /// **'The SMS code expired. Request another code.'**
  String get expiredSms;

  /// No description provided for @checkConnection.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get checkConnection;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get tooManyAttempts;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete this request. Try again.'**
  String get authFailed;

  /// No description provided for @emailRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Please sign in.'**
  String get emailRegistered;

  /// No description provided for @passwordLength.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters'**
  String get passwordLength;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'If this address has an account, a reset link will be sent.'**
  String get resetSent;

  /// No description provided for @phoneSignIn.
  ///
  /// In en, this message translates to:
  /// **'Phone sign-in'**
  String get phoneSignIn;

  /// No description provided for @emailSignIn.
  ///
  /// In en, this message translates to:
  /// **'Email sign-in'**
  String get emailSignIn;

  /// No description provided for @completeProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeProfile;

  /// No description provided for @missingProfile.
  ///
  /// In en, this message translates to:
  /// **'This account has no GoviHub profile yet. Complete registration to continue.'**
  String get missingProfile;

  /// No description provided for @profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile.'**
  String get profileLoadFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @optionalDistrict.
  ///
  /// In en, this message translates to:
  /// **'District (optional)'**
  String get optionalDistrict;

  /// No description provided for @optionalEmail.
  ///
  /// In en, this message translates to:
  /// **'Email address (optional)'**
  String get optionalEmail;

  /// No description provided for @smsConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree to send my phone number to Google for SMS verification.'**
  String get smsConsent;

  /// No description provided for @phoneRegistered.
  ///
  /// In en, this message translates to:
  /// **'This phone number already has an account. You are signed in.'**
  String get phoneRegistered;

  /// No description provided for @wrongAccount.
  ///
  /// In en, this message translates to:
  /// **'This action requires the correct GoviHub account.'**
  String get wrongAccount;

  /// No description provided for @phoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Phone sign-in is unavailable. Use email or try again later.'**
  String get phoneUnavailable;

  /// No description provided for @vegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get vegetables;

  /// No description provided for @fruits.
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get fruits;

  /// No description provided for @grains.
  ///
  /// In en, this message translates to:
  /// **'Grains'**
  String get grains;

  /// No description provided for @otherCategory.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherCategory;

  /// No description provided for @measurementUnit.
  ///
  /// In en, this message translates to:
  /// **'Measurement unit'**
  String get measurementUnit;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @productLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load products.'**
  String get productLoadFailed;

  /// No description provided for @validQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity'**
  String get validQuantity;

  /// No description provided for @validPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price'**
  String get validPrice;

  /// No description provided for @deleteProductQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove this product from the marketplace?'**
  String get deleteProductQuestion;

  /// No description provided for @minimumQuantity.
  ///
  /// In en, this message translates to:
  /// **'Minimum quantity'**
  String get minimumQuantity;

  /// No description provided for @maximumUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Maximum unit price'**
  String get maximumUnitPrice;

  /// No description provided for @minimumUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Minimum unit price'**
  String get minimumUnitPrice;

  /// No description provided for @matchProducts.
  ///
  /// In en, this message translates to:
  /// **'Match products'**
  String get matchProducts;

  /// No description provided for @preferredDistrict.
  ///
  /// In en, this message translates to:
  /// **'Preferred district'**
  String get preferredDistrict;

  /// No description provided for @matchesOnly.
  ///
  /// In en, this message translates to:
  /// **'Show matches only'**
  String get matchesOnly;

  /// No description provided for @estimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total'**
  String get estimatedTotal;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @quantityChanged.
  ///
  /// In en, this message translates to:
  /// **'The quantity or price changed. Open the product again.'**
  String get quantityChanged;

  /// No description provided for @markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get markCompleted;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @reportProduct.
  ///
  /// In en, this message translates to:
  /// **'Report product'**
  String get reportProduct;

  /// No description provided for @reportUser.
  ///
  /// In en, this message translates to:
  /// **'Report user'**
  String get reportUser;

  /// No description provided for @reportReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reportReason;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Report submitted'**
  String get reportSent;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviews;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @markRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markRead;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @productUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This product is no longer available.'**
  String get productUnavailable;

  /// No description provided for @reviewExists.
  ///
  /// In en, this message translates to:
  /// **'You already reviewed this purchase.'**
  String get reviewExists;

  /// No description provided for @farmerProfile.
  ///
  /// In en, this message translates to:
  /// **'Farmer profile'**
  String get farmerProfile;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @acceptRequest.
  ///
  /// In en, this message translates to:
  /// **'Accept request'**
  String get acceptRequest;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get rejectRequest;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get appearanceDark;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get appearanceSystem;

  /// No description provided for @appearanceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your appearance preference. Please try again.'**
  String get appearanceSaveFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'si', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'si':
      return AppLocalizationsSi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
