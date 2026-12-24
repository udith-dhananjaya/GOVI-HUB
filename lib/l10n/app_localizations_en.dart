// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get farmerRequestSubtitle => 'Request to purchase';

  @override
  String get marketUnavailableHint => 'Check back for new market reports.';

  @override
  String get marketDemoData => 'Demo Data';

  @override
  String farmerWelcomeNamed(String name) {
    return 'Welcome, $name';
  }

  @override
  String get farmerDashboardDescription =>
      'Check market prices, manage your produce listings, and review purchase requests.';

  @override
  String get dailyMarketPrices => 'Daily Market Prices';

  @override
  String get marketWholesale => 'Wholesale Price';

  @override
  String get marketRetail => 'Retail Price';

  @override
  String get marketPreviousPrice => 'Previous Price';

  @override
  String get marketPriceIncrease => 'Price Increase';

  @override
  String get marketPriceDecrease => 'Price Decrease';

  @override
  String get marketNoChange => 'No Change';

  @override
  String get marketLastUpdated => 'Last Updated';

  @override
  String get marketLabel => 'Market';

  @override
  String get viewAllPrices => 'View All Prices';

  @override
  String get marketPriceHistory => 'Price History';

  @override
  String get marketReferencePrice => 'Market Reference Price';

  @override
  String get marketSellingPrice => 'Your Selling Price';

  @override
  String get marketUnavailable => 'Prices Currently Unavailable';

  @override
  String get marketAllCategories => 'All categories';

  @override
  String get marketAllMarkets => 'All markets';

  @override
  String get marketAllKinds => 'All price types';

  @override
  String get marketPriceType => 'Price type';

  @override
  String get marketSearch => 'Search by product name';

  @override
  String get marketReported => 'Reported';

  @override
  String get marketPublished => 'Published';

  @override
  String get marketSource => 'Official source';

  @override
  String get marketCached => 'Offline · Showing saved prices';

  @override
  String get marketStale => 'Earlier report';

  @override
  String get marketLoadError => 'Could not load market prices.';

  @override
  String get marketRetry => 'Try again';

  @override
  String get marketNoResults => 'No prices match these filters.';

  @override
  String get marketCurrentPrice => 'Latest Reported Price';

  @override
  String get marketNoPrevious => 'No comparable previous price';

  @override
  String get marketWholesaleTab => 'Wholesale';

  @override
  String get marketRetailTab => 'Retail';

  @override
  String get marketDate => 'Date';

  @override
  String marketPricePerUnit(String unit) {
    return 'Price per $unit';
  }

  @override
  String marketPerUnit(String unit) {
    return 'per $unit';
  }

  @override
  String marketRupees(String amount) {
    return 'Rs. $amount';
  }

  @override
  String marketUpBy(String amount) {
    return 'Up $amount';
  }

  @override
  String marketDownBy(String amount) {
    return 'Down $amount';
  }

  @override
  String get marketPreviousUnavailable => 'Previous price unavailable';

  @override
  String get marketPreviousProduct => 'Previous product';

  @override
  String get marketNextProduct => 'Next product';

  @override
  String get marketUnitKg => 'kg';

  @override
  String get marketUnitGram => 'g';

  @override
  String get marketUnitLitre => 'L';

  @override
  String get marketUnitPiece => 'each';

  @override
  String get marketLoading => 'Loading market prices…';

  @override
  String get splashTagline => 'Fresh from Sri Lankan farms.';

  @override
  String get roleWelcomeTitle => 'How would you like to use GoviHub?';

  @override
  String get roleFarmerDescription =>
      'Sell your harvest and manage your products.';

  @override
  String get roleCustomerDescription =>
      'Find fresh produce from local farmers.';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get continueToAccount =>
      'Sign in to continue to your GoviHub account.';

  @override
  String get contactDetails => 'Contact details';

  @override
  String get accountSecurity => 'Secure your account';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get otpEntryHint => 'Enter the 6-digit code from your SMS.';

  @override
  String get changePhoneNumber => 'Change phone number';

  @override
  String get saveAndContinue => 'Save and continue';

  @override
  String onboardingProgress(int step) {
    return 'Step $step of 3';
  }

  @override
  String get marketFilters => 'Filters';

  @override
  String get applyMarketFilters => 'Apply filters';

  @override
  String get resetMarketFilters => 'Reset filters';

  @override
  String get activeMarketFilters => 'Filters applied';

  @override
  String get marketProductInfo => 'Product information';

  @override
  String get marketPriceQuantity => 'Price and quantity';

  @override
  String get findMatches => 'Find matches';

  @override
  String get matchesHelp =>
      'Enter a product, your budget per unit, and the quantity you need.';

  @override
  String get noProductMatches => 'No products match your filters.';

  @override
  String get purchaseMessage => 'Message to the farmer (optional)';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get productSaved => 'Product saved';

  @override
  String get chooseDistrict => 'Any district';

  @override
  String get manageRequestTitle => 'Manage requests';

  @override
  String get allItems => 'All';

  @override
  String get noFilteredRequests => 'No requests match this status.';

  @override
  String get confirmRequestAction => 'Confirm this change to the request.';

  @override
  String get requestSubmitted => 'Request submitted';

  @override
  String get updatedOn => 'Last updated';

  @override
  String get todayGroup => 'Today';

  @override
  String get yesterdayGroup => 'Yesterday';

  @override
  String get earlierGroup => 'Earlier';

  @override
  String get noUnread => 'No unread notifications.';

  @override
  String get ratingPrompt => 'Choose a rating';

  @override
  String get ratingVeryPoor => 'Very poor';

  @override
  String get ratingPoor => 'Poor';

  @override
  String get ratingFair => 'Fair';

  @override
  String get ratingGood => 'Good';

  @override
  String get ratingExcellent => 'Excellent';

  @override
  String get reviewSaved => 'Review submitted.';

  @override
  String get reviewUnavailable => 'This request is not eligible for a review.';

  @override
  String get submitReport => 'Submit report';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get savedProfile => 'Profile changes saved.';

  @override
  String get discardProfileChanges => 'Leave without saving your changes?';

  @override
  String get leavePage => 'Leave';

  @override
  String get confirmLogout => 'Sign out of GoviHub?';

  @override
  String get preferences => 'Preferences';

  @override
  String get accountSection => 'Account';

  @override
  String get sessionSection => 'Session';

  @override
  String get appPurpose =>
      'GoviHub connects Sri Lankan farmers directly with customers, helps farmers reach more buyers, and supports informed pricing decisions.';

  @override
  String get helpAccountGuide =>
      'Choose Farmer to register with a Sri Lankan mobile number and verify the SMS code. Choose Customer to register with an email and password.';

  @override
  String get helpListingGuide =>
      'Open Add New Product and take a photo with the in-app camera. To update price or stock, open My Products and edit the listing.';

  @override
  String get helpBrowseGuide =>
      'Search by product name or apply filters in Browse Products. In Match Products, enter the product name, maximum unit price and quantity in the selected unit.';

  @override
  String get helpRequestGuide =>
      'Open an available listing to send a request. Farmers can accept or reject pending requests and mark accepted requests complete. Customers can cancel a pending request.';

  @override
  String get helpTrustGuide =>
      'A customer can review a farmer once per completed request. Use Report on a product, public profile, or request details to describe a problem.';

  @override
  String get helpMarketGuide =>
      'Open Daily Market Prices from the farmer dashboard. Demo Data shows historical reports for demonstration. Check the displayed reporting date.';

  @override
  String get helpSettingsGuide =>
      'Use Settings to change the language. Open your profile to edit your details, or select Logout and confirm to sign out.';

  @override
  String appVersionText(String version) {
    return 'Version $version';
  }

  @override
  String requestCountText(int count) {
    return 'Requests: $count';
  }

  @override
  String starsLabelText(int count) {
    return '$count out of 5 stars';
  }

  @override
  String get appTitle => 'GoviHub';

  @override
  String get welcome => 'Welcome to GoviHub';

  @override
  String get getStarted => 'Get Started';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get skip => 'Skip';

  @override
  String get home => 'Home';

  @override
  String get products => 'Products';

  @override
  String get requests => 'Requests';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get english => 'English';

  @override
  String get sinhala => 'Sinhala';

  @override
  String get tamil => 'Tamil';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get takeProductPhoto => 'Take Product Photo';

  @override
  String get capturePhoto => 'Capture Photo';

  @override
  String get photoPreview => 'Product photo preview';

  @override
  String get retakePhoto => 'Retake Photo';

  @override
  String get confirmPhoto => 'Confirm Photo';

  @override
  String get retryCamera => 'Retry Camera';

  @override
  String get flashAuto => 'Flash automatic';

  @override
  String get flashOff => 'Flash off';

  @override
  String get cameraPermissionDenied =>
      'Camera access is unavailable. Allow camera access in your device settings, then try again.';

  @override
  String get cameraFailed =>
      'Could not open the camera or process the photo. Please try again.';

  @override
  String get photoRequired => 'Take a product photo before saving.';

  @override
  String get photoUploadFailed =>
      'Could not save the product photo. Please try again.';

  @override
  String get photoUnavailable => 'Product photo unavailable';

  @override
  String get productPhotoInstructions =>
      'Take a current photo of the actual product you are listing.';

  @override
  String get cameraCaptured => 'Camera captured';

  @override
  String reportedCaptureTime(String dateTime) {
    return 'Reported capture time: $dateTime';
  }

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get search => 'Search';

  @override
  String get login => 'Login';

  @override
  String get register => 'Register';

  @override
  String get logout => 'Logout';

  @override
  String get email => 'Email Address';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get address => 'Address';

  @override
  String get farmer => 'Farmer';

  @override
  String get customer => 'Customer';

  @override
  String get chooseRole => 'Choose Your Role';

  @override
  String get farmerDashboard => 'Farmer Dashboard';

  @override
  String get customerDashboard => 'Customer Dashboard';

  @override
  String get addProduct => 'Add New Product';

  @override
  String get editProduct => 'Edit Product';

  @override
  String get updateProduct => 'Update Product';

  @override
  String get myProducts => 'My Products';

  @override
  String get manageProducts => 'Manage Products';

  @override
  String get purchaseRequests => 'Purchase Requests';

  @override
  String get ratingsReviews => 'Ratings & Reviews';

  @override
  String get browseProducts => 'Browse Products';

  @override
  String get myRequests => 'My Requests';

  @override
  String get notifications => 'Notifications';

  @override
  String get availability => 'Availability';

  @override
  String get available => 'Available';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get productName => 'Product Name';

  @override
  String get category => 'Category';

  @override
  String get price => 'Price';

  @override
  String get quantity => 'Quantity';

  @override
  String get description => 'Description';

  @override
  String get farmerDetails => 'Farmer Details';

  @override
  String get sendRequest => 'Send Purchase Request';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get pending => 'Pending';

  @override
  String get approved => 'Approved';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get about => 'About GoviHub';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enableNotifications => 'Enable Notifications';

  @override
  String get chooseYourLanguage => 'Choose Your Language';

  @override
  String get languageDescription =>
      'Select your preferred language for GoviHub.';

  @override
  String get welcomeDescription =>
      'Connect directly with farmers and buy fresh products.';

  @override
  String get noProducts => 'No products available';

  @override
  String get noRequests => 'No requests available';

  @override
  String get submit => 'Submit';

  @override
  String get update => 'Update';

  @override
  String get viewDetails => 'View Details';

  @override
  String get rateFarmer => 'Rate Farmer';

  @override
  String get writeReview => 'Write a Review';

  @override
  String get totalProducts => 'Total Products';

  @override
  String get totalRequests => 'Total Requests';

  @override
  String get onboardingTitle1 => 'Welcome to GoviHub';

  @override
  String get onboardingDescription1 =>
      'Connect with farmers and discover fresh agricultural products.';

  @override
  String get onboardingTitle2 => 'Fresh Products Directly';

  @override
  String get onboardingDescription2 =>
      'Explore fresh products directly from local farmers without unnecessary intermediaries.';

  @override
  String get onboardingTitle3 => 'Grow Together';

  @override
  String get onboardingDescription3 =>
      'Build trusted connections between farmers and customers.';

  @override
  String get farmerWelcome => 'Welcome, Farmer!';

  @override
  String get customerWelcome => 'Welcome!';

  @override
  String customerWelcomeNamed(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get customerDashboardDescription =>
      'Discover fresh products and connect directly with local farmers.';

  @override
  String get customerSearchHint => 'Search fresh products...';

  @override
  String get categories => 'Categories';

  @override
  String get allProducts => 'All';

  @override
  String get myProfile => 'My Profile';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get recentRequests => 'Recent Requests';

  @override
  String get featuredProducts => 'Featured Products';

  @override
  String get viewAll => 'View All';

  @override
  String get perKg => 'per kg';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get requestDate => 'Request Date';

  @override
  String get status => 'Status';

  @override
  String get verifiedFarmer => 'Verified Farmer';

  @override
  String get emailSupport => 'Email Support';

  @override
  String get phoneSupport => 'Phone Support';

  @override
  String get workingHours => 'Working Hours';

  @override
  String get faq => 'Frequently Asked Questions';

  @override
  String get accountQuestion => 'How can I create an account?';

  @override
  String get accountAnswer => 'Select Register and enter your details.';

  @override
  String get contactFarmerQuestion => 'How can I contact a farmer?';

  @override
  String get contactFarmerAnswer =>
      'Open a product and send a purchase request.';

  @override
  String get onlinePaymentQuestion => 'Can I pay online?';

  @override
  String get onlinePaymentAnswer =>
      'Online payments are not supported in this version of GoviHub.';

  @override
  String get aboutGoviHub => 'About GoviHub';

  @override
  String get connectingFarmers => 'Connecting Farmers & Customers';

  @override
  String get directMarketplace => 'Direct Marketplace';

  @override
  String get directMarketplaceDescription =>
      'Farmers can list their agricultural products.';

  @override
  String get purchaseRequestsDescription =>
      'Customers can send requests directly to farmers.';

  @override
  String get ratingsReviewsDescription =>
      'Customers can rate farmers and share feedback.';

  @override
  String get availabilityUpdates => 'Availability Updates';

  @override
  String get availabilityUpdatesDescription =>
      'Farmers can update product quantities and availability.';

  @override
  String get requestSent => 'Purchase request sent successfully';

  @override
  String get selectRating => 'Please select a rating';

  @override
  String get fillAllFields => 'Please fill all fields';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get registrationSuccess => 'Registration completed';

  @override
  String get sendSms => 'Send SMS code';

  @override
  String get resendSms => 'Resend code';

  @override
  String get smsCode => 'Verification code';

  @override
  String get verifyPhone => 'Verify phone';

  @override
  String get validMobile => 'Enter a valid Sri Lankan mobile number';

  @override
  String get validEmail => 'Enter a valid email address';

  @override
  String get incorrectCredentials => 'Incorrect email or password';

  @override
  String get invalidSms => 'The SMS code is incorrect';

  @override
  String get expiredSms => 'The SMS code expired. Request another code.';

  @override
  String get checkConnection =>
      'Please check your internet connection and try again.';

  @override
  String get tooManyAttempts => 'Too many attempts. Try again later.';

  @override
  String get authFailed => 'Could not complete this request. Try again.';

  @override
  String get emailRegistered =>
      'This email is already registered. Please sign in.';

  @override
  String get passwordLength => 'Use at least 6 characters';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetSent =>
      'If this address has an account, a reset link will be sent.';

  @override
  String get phoneSignIn => 'Phone sign-in';

  @override
  String get emailSignIn => 'Email sign-in';

  @override
  String get completeProfile => 'Complete your profile';

  @override
  String get missingProfile =>
      'This account has no GoviHub profile yet. Complete registration to continue.';

  @override
  String get profileLoadFailed => 'Could not load your profile.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get optionalDistrict => 'District (optional)';

  @override
  String get optionalEmail => 'Email address (optional)';

  @override
  String get smsConsent =>
      'I agree to send my phone number to Google for SMS verification.';

  @override
  String get phoneRegistered =>
      'This phone number already has an account. You are signed in.';

  @override
  String get wrongAccount =>
      'This action requires the correct GoviHub account.';

  @override
  String get phoneUnavailable =>
      'Phone sign-in is unavailable. Use email or try again later.';

  @override
  String get vegetables => 'Vegetables';

  @override
  String get fruits => 'Fruits';

  @override
  String get grains => 'Grains';

  @override
  String get otherCategory => 'Other';

  @override
  String get measurementUnit => 'Measurement unit';

  @override
  String get district => 'District';

  @override
  String get location => 'Location';

  @override
  String get productLoadFailed => 'Could not load products.';

  @override
  String get validQuantity => 'Enter a valid quantity';

  @override
  String get validPrice => 'Enter a valid price';

  @override
  String get deleteProductQuestion =>
      'Remove this product from the marketplace?';

  @override
  String get minimumQuantity => 'Minimum quantity';

  @override
  String get maximumUnitPrice => 'Maximum unit price';

  @override
  String get minimumUnitPrice => 'Minimum unit price';

  @override
  String get matchProducts => 'Match products';

  @override
  String get preferredDistrict => 'Preferred district';

  @override
  String get matchesOnly => 'Show matches only';

  @override
  String get estimatedTotal => 'Estimated total';

  @override
  String get accepted => 'Accepted';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get quantityChanged =>
      'The quantity or price changed. Open the product again.';

  @override
  String get markCompleted => 'Mark completed';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get reportProduct => 'Report product';

  @override
  String get reportUser => 'Report user';

  @override
  String get reportReason => 'Reason';

  @override
  String get reportSent => 'Report submitted';

  @override
  String get reviews => 'Reviews';

  @override
  String get noReviews => 'No reviews yet';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get markRead => 'Mark as read';

  @override
  String get unread => 'Unread';

  @override
  String get productUnavailable => 'This product is no longer available.';

  @override
  String get reviewExists => 'You already reviewed this purchase.';

  @override
  String get farmerProfile => 'Farmer profile';

  @override
  String get rejected => 'Rejected';

  @override
  String get completed => 'Completed';

  @override
  String get acceptRequest => 'Accept request';

  @override
  String get rejectRequest => 'Reject request';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceLight => 'Light Mode';

  @override
  String get appearanceDark => 'Dark Mode';

  @override
  String get appearanceSystem => 'System Default';

  @override
  String get appearanceSaveFailed =>
      'Could not save your appearance preference. Please try again.';
}
