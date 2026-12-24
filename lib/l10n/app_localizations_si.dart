// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Sinhala Sinhalese (`si`).
class AppLocalizationsSi extends AppLocalizations {
  AppLocalizationsSi([String locale = 'si']) : super(locale);

  @override
  String get farmerRequestSubtitle => 'මිලදී ගැනීමේ ඉල්ලීම';

  @override
  String get marketUnavailableHint => 'නව වෙළඳපොළ වාර්තා සඳහා පසුව බලන්න.';

  @override
  String get marketDemoData => 'ආදර්ශ දත්ත';

  @override
  String farmerWelcomeNamed(String name) {
    return 'සාදරයෙන් පිළිගනිමු, $name';
  }

  @override
  String get farmerDashboardDescription =>
      'වෙළඳපොළ මිල බලන්න, ඔබේ නිෂ්පාදන ලැයිස්තු කළමනාකරණය කරන්න, මිලදී ගැනීමේ ඉල්ලීම් පරීක්ෂා කරන්න.';

  @override
  String get dailyMarketPrices => 'දෛනික වෙළඳපොළ මිල';

  @override
  String get marketWholesale => 'තොග මිල';

  @override
  String get marketRetail => 'සිල්ලර මිල';

  @override
  String get marketPreviousPrice => 'පෙර මිල';

  @override
  String get marketPriceIncrease => 'මිල වැඩිවීම';

  @override
  String get marketPriceDecrease => 'මිල අඩුවීම';

  @override
  String get marketNoChange => 'වෙනසක් නැත';

  @override
  String get marketLastUpdated => 'අවසන් යාවත්කාලීනය';

  @override
  String get marketLabel => 'වෙළඳපොළ';

  @override
  String get viewAllPrices => 'සියලු මිල බලන්න';

  @override
  String get marketPriceHistory => 'මිල ඉතිහාසය';

  @override
  String get marketReferencePrice => 'යොමු වෙළඳපොළ මිල';

  @override
  String get marketSellingPrice => 'ඔබේ විකිණුම් මිල';

  @override
  String get marketUnavailable => 'දැනට මිල නොමැත';

  @override
  String get marketAllCategories => 'සියලු කාණ්ඩ';

  @override
  String get marketAllMarkets => 'සියලු වෙළඳපොළ';

  @override
  String get marketAllKinds => 'සියලු මිල වර්ග';

  @override
  String get marketPriceType => 'මිල වර්ගය';

  @override
  String get marketSearch => 'නිෂ්පාදන නමෙන් සොයන්න';

  @override
  String get marketReported => 'වාර්තා කළ දිනය';

  @override
  String get marketPublished => 'ප්‍රකාශිත දිනය';

  @override
  String get marketSource => 'නිල මූලාශ්‍රය';

  @override
  String get marketCached => 'නොබැඳි · සුරකින ලද මිල පෙන්වයි';

  @override
  String get marketStale => 'පෙර වාර්තාවකි';

  @override
  String get marketLoadError => 'වෙළඳපොළ මිල ලබාගත නොහැකි විය.';

  @override
  String get marketRetry => 'නැවත උත්සාහ කරන්න';

  @override
  String get marketNoResults => 'මෙම පෙරහන්වලට ගැළපෙන මිල නොමැත.';

  @override
  String get marketCurrentPrice => 'නවතම වාර්තාගත මිල';

  @override
  String get marketNoPrevious => 'සැසඳිය හැකි පෙර මිලක් නැත';

  @override
  String get marketWholesaleTab => 'තොග';

  @override
  String get marketRetailTab => 'සිල්ලර';

  @override
  String get marketDate => 'දිනය';

  @override
  String marketPricePerUnit(String unit) {
    return '$unit එකක මිල';
  }

  @override
  String marketPerUnit(String unit) {
    return '$unit එකකට';
  }

  @override
  String marketRupees(String amount) {
    return 'රු. $amount';
  }

  @override
  String marketUpBy(String amount) {
    return '$amount කින් ඉහළට';
  }

  @override
  String marketDownBy(String amount) {
    return '$amount කින් පහළට';
  }

  @override
  String get marketPreviousUnavailable => 'පෙර මිල ලබාගත නොහැක';

  @override
  String get marketPreviousProduct => 'පෙර නිෂ්පාදනය';

  @override
  String get marketNextProduct => 'ඊළඟ නිෂ්පාදනය';

  @override
  String get marketUnitKg => 'කි.ග්‍රෑ.';

  @override
  String get marketUnitGram => 'ග්‍රෑ.';

  @override
  String get marketUnitLitre => 'ලී.';

  @override
  String get marketUnitPiece => 'එකකට';

  @override
  String get marketLoading => 'වෙළඳපොළ මිල පූරණය වෙමින්…';

  @override
  String get splashTagline => 'ශ්‍රී ලංකාවේ ගොවිබිම්වලින් නැවුම් නිෂ්පාදන.';

  @override
  String get roleWelcomeTitle => 'ඔබ GoviHub භාවිත කිරීමට කැමති කෙසේද?';

  @override
  String get roleFarmerDescription =>
      'ඔබේ අස්වැන්න විකුණා නිෂ්පාදන කළමනාකරණය කරන්න.';

  @override
  String get roleCustomerDescription =>
      'දේශීය ගොවීන්ගෙන් නැවුම් නිෂ්පාදන සොයා ගන්න.';

  @override
  String get welcomeBack => 'නැවත සාදරයෙන් පිළිගනිමු';

  @override
  String get continueToAccount => 'ඔබේ GoviHub ගිණුමට පිවිසෙන්න.';

  @override
  String get contactDetails => 'සම්බන්ධතා විස්තර';

  @override
  String get accountSecurity => 'ඔබේ ගිණුම ආරක්ෂා කරන්න';

  @override
  String get showPassword => 'මුරපදය පෙන්වන්න';

  @override
  String get hidePassword => 'මුරපදය සඟවන්න';

  @override
  String get otpEntryHint => 'SMS පණිවිඩයේ ඉලක්කම් 6ක කේතය ඇතුළත් කරන්න.';

  @override
  String get changePhoneNumber => 'දුරකථන අංකය වෙනස් කරන්න';

  @override
  String get saveAndContinue => 'සුරකින්න සහ ඉදිරියට යන්න';

  @override
  String onboardingProgress(int step) {
    return 'පියවර $step / 3';
  }

  @override
  String get marketFilters => 'පෙරහන්';

  @override
  String get applyMarketFilters => 'පෙරහන් යොදන්න';

  @override
  String get resetMarketFilters => 'පෙරහන් ඉවත් කරන්න';

  @override
  String get activeMarketFilters => 'පෙරහන් යොදා ඇත';

  @override
  String get marketProductInfo => 'නිෂ්පාදන තොරතුරු';

  @override
  String get marketPriceQuantity => 'මිල සහ ප්‍රමාණය';

  @override
  String get findMatches => 'ගැළපෙන නිෂ්පාදන සොයන්න';

  @override
  String get matchesHelp =>
      'නිෂ්පාදනය, ඒකකයකට වැය කළ හැකි මුදල සහ අවශ්‍ය ප්‍රමාණය ඇතුළත් කරන්න.';

  @override
  String get noProductMatches => 'ඔබේ පෙරහන්වලට ගැළපෙන නිෂ්පාදන නැත.';

  @override
  String get purchaseMessage => 'ගොවියාට පණිවිඩයක් (විකල්ප)';

  @override
  String get outOfStock => 'තොග අවසන්';

  @override
  String get productSaved => 'නිෂ්පාදනය සුරකින ලදී';

  @override
  String get chooseDistrict => 'ඕනෑම දිස්ත්‍රික්කයක්';

  @override
  String get manageRequestTitle => 'ඉල්ලීම් කළමනාකරණය';

  @override
  String get allItems => 'සියල්ල';

  @override
  String get noFilteredRequests => 'මෙම තත්ත්වයට ගැළපෙන ඉල්ලීම් නැත.';

  @override
  String get confirmRequestAction => 'ඉල්ලීමේ මෙම වෙනස තහවුරු කරන්න.';

  @override
  String get requestSubmitted => 'ඉල්ලීම යවා ඇත';

  @override
  String get updatedOn => 'අවසන් යාවත්කාලීනය';

  @override
  String get todayGroup => 'අද';

  @override
  String get yesterdayGroup => 'ඊයේ';

  @override
  String get earlierGroup => 'පෙර';

  @override
  String get noUnread => 'කියවා නැති දැනුම්දීම් නැත.';

  @override
  String get ratingPrompt => 'ඇගයීමක් තෝරන්න';

  @override
  String get ratingVeryPoor => 'ඉතා දුර්වලයි';

  @override
  String get ratingPoor => 'දුර්වලයි';

  @override
  String get ratingFair => 'සාමාන්‍යයි';

  @override
  String get ratingGood => 'හොඳයි';

  @override
  String get ratingExcellent => 'විශිෂ්ටයි';

  @override
  String get reviewSaved => 'සමාලෝචනය යවා ඇත.';

  @override
  String get reviewUnavailable => 'මෙම ඉල්ලීම ඇගයීමට සුදුසු නැත.';

  @override
  String get submitReport => 'වාර්තාව යවන්න';

  @override
  String get editProfileTitle => 'පැතිකඩ සංස්කරණය';

  @override
  String get savedProfile => 'පැතිකඩ වෙනස්කම් සුරකින ලදී.';

  @override
  String get discardProfileChanges => 'වෙනස්කම් සුරැකීමකින් තොරව පිටවන්නද?';

  @override
  String get leavePage => 'පිටවන්න';

  @override
  String get confirmLogout => 'GoviHub වෙතින් ඉවත් වන්නද?';

  @override
  String get preferences => 'අභිරුචි';

  @override
  String get accountSection => 'ගිණුම';

  @override
  String get sessionSection => 'පිවිසුම';

  @override
  String get appPurpose =>
      'GoviHub ශ්‍රී ලංකාවේ ගොවීන් පාරිභෝගිකයන් සමඟ සෘජුව සම්බන්ධ කරයි. එය වැඩි ගැනුම්කරුවන් පිරිසක් වෙත ළඟා වීමට සහ මිල තීරණ ගැනීමට ගොවීන්ට උපකාර කරයි.';

  @override
  String get helpAccountGuide =>
      'ශ්‍රී ලංකා ජංගම අංකයකින් ලියාපදිංචි වීමට ගොවියා තෝරා SMS කේතය තහවුරු කරන්න. විද්‍යුත් තැපෑල සහ මුරපදයකින් ලියාපදිංචි වීමට පාරිභෝගිකයා තෝරන්න.';

  @override
  String get helpListingGuide =>
      'නව නිෂ්පාදනයක් එක් කර යෙදුමේ කැමරාවෙන් ඡායාරූපයක් ගන්න. මිල හෝ තොගය වෙනස් කිරීමට මගේ නිෂ්පාදන වෙත ගොස් සංස්කරණය කරන්න.';

  @override
  String get helpBrowseGuide =>
      'නිෂ්පාදන නාමයෙන් සොයන්න හෝ පෙරහන් යොදන්න. ගැළපෙන නිෂ්පාදන සෙවීමට නම, උපරිම ඒකක මිල සහ තෝරාගත් ඒකකයේ ප්‍රමාණය ඇතුළත් කරන්න.';

  @override
  String get helpRequestGuide =>
      'ලබාගත හැකි නිෂ්පාදනයක් විවෘත කර ඉල්ලීමක් යවන්න. ගොවීන්ට පොරොත්තු ඉල්ලීම් පිළිගැනීමට හෝ ප්‍රතික්ෂේප කිරීමටත් පිළිගත් ඉල්ලීම් සම්පූර්ණ කිරීමටත් හැකිය. පාරිභෝගිකයන්ට පොරොත්තු ඉල්ලීම් අවලංගු කළ හැකිය.';

  @override
  String get helpTrustGuide =>
      'සම්පූර්ණ කළ එක් ඉල්ලීමකට ගොවියා එක් වරක් ඇගයිය හැකිය. ගැටලුවක් විස්තර කිරීමට නිෂ්පාදනයේ, පොදු පැතිකඩේ හෝ ඉල්ලීම් විස්තරයේ වාර්තා කිරීම භාවිත කරන්න.';

  @override
  String get helpMarketGuide =>
      'ගොවි උපකරණ පුවරුවෙන් දෛනික වෙළඳපොළ මිල විවෘත කරන්න. ආදර්ශ දත්ත පැරණි වාර්තා පෙන්වයි. පෙන්වන වාර්තා දිනය බලන්න.';

  @override
  String get helpSettingsGuide =>
      'භාෂාව වෙනස් කිරීමට සැකසුම් භාවිත කරන්න. විස්තර වෙනස් කිරීමට පැතිකඩ විවෘත කරන්න. ඉවත් වීමට පිටවීම තෝරා තහවුරු කරන්න.';

  @override
  String appVersionText(String version) {
    return 'අනුවාදය $version';
  }

  @override
  String requestCountText(int count) {
    return 'ඉල්ලීම්: $count';
  }

  @override
  String starsLabelText(int count) {
    return 'තරු 5 න් $count';
  }

  @override
  String get appTitle => 'GoviHub';

  @override
  String get welcome => 'GoviHub වෙත සාදරයෙන් පිළිගනිමු';

  @override
  String get getStarted => 'ආරම්භ කරන්න';

  @override
  String get next => 'ඊළඟ';

  @override
  String get back => 'ආපසු';

  @override
  String get skip => 'මඟ හරින්න';

  @override
  String get home => 'මුල් පිටුව';

  @override
  String get products => 'නිෂ්පාදන';

  @override
  String get requests => 'ඉල්ලීම්';

  @override
  String get profile => 'පැතිකඩ';

  @override
  String get settings => 'සැකසුම්';

  @override
  String get language => 'භාෂාව';

  @override
  String get selectLanguage => 'භාෂාව තෝරන්න';

  @override
  String get english => 'ඉංග්‍රීසි';

  @override
  String get sinhala => 'සිංහල';

  @override
  String get tamil => 'දෙමළ';

  @override
  String get save => 'සුරකින්න';

  @override
  String get cancel => 'අවලංගු කරන්න';

  @override
  String get takeProductPhoto => 'නිෂ්පාදනයේ ඡායාරූපයක් ගන්න';

  @override
  String get capturePhoto => 'ඡායාරූපය ගන්න';

  @override
  String get photoPreview => 'නිෂ්පාදන ඡායාරූපයේ පෙරදසුන';

  @override
  String get retakePhoto => 'නැවත ඡායාරූපයක් ගන්න';

  @override
  String get confirmPhoto => 'ඡායාරූපය තහවුරු කරන්න';

  @override
  String get retryCamera => 'කැමරාව නැවත උත්සාහ කරන්න';

  @override
  String get flashAuto => 'ෆ්ලෑෂ් ස්වයංක්‍රීයයි';

  @override
  String get flashOff => 'ෆ්ලෑෂ් අක්‍රියයි';

  @override
  String get cameraPermissionDenied =>
      'කැමරාවට ප්‍රවේශ විය නොහැක. උපාංග සැකසීම් තුළ කැමරාවට අවසර දී නැවත උත්සාහ කරන්න.';

  @override
  String get cameraFailed =>
      'කැමරාව විවෘත කිරීමට හෝ ඡායාරූපය සැකසීමට නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get photoRequired => 'සුරැකීමට පෙර නිෂ්පාදනයේ ඡායාරූපයක් ගන්න.';

  @override
  String get photoUploadFailed =>
      'නිෂ්පාදන ඡායාරූපය සුරැකීමට නොහැකි විය. නැවත උත්සාහ කරන්න.';

  @override
  String get photoUnavailable => 'නිෂ්පාදන ඡායාරූපය ලබා ගත නොහැක';

  @override
  String get productPhotoInstructions =>
      'ඔබ ලැයිස්තුගත කරන සැබෑ නිෂ්පාදනයේ වත්මන් ඡායාරූපයක් ගන්න.';

  @override
  String get cameraCaptured => 'කැමරාවෙන් ගත් ඡායාරූපයකි';

  @override
  String reportedCaptureTime(String dateTime) {
    return 'ඡායාරූපය ගත් බව සඳහන් වේලාව: $dateTime';
  }

  @override
  String get edit => 'සංස්කරණය කරන්න';

  @override
  String get delete => 'මකන්න';

  @override
  String get search => 'සොයන්න';

  @override
  String get login => 'ඇතුළු වන්න';

  @override
  String get register => 'ලියාපදිංචි වන්න';

  @override
  String get logout => 'ඉවත් වන්න';

  @override
  String get email => 'විද්‍යුත් තැපැල් ලිපිනය';

  @override
  String get password => 'මුරපදය';

  @override
  String get confirmPassword => 'මුරපදය තහවුරු කරන්න';

  @override
  String get fullName => 'සම්පූර්ණ නම';

  @override
  String get phoneNumber => 'දුරකථන අංකය';

  @override
  String get address => 'ලිපිනය';

  @override
  String get farmer => 'ගොවියා';

  @override
  String get customer => 'පාරිභෝගිකයා';

  @override
  String get chooseRole => 'ඔබගේ භූමිකාව තෝරන්න';

  @override
  String get farmerDashboard => 'ගොවි පාලක පුවරුව';

  @override
  String get customerDashboard => 'පාරිභෝගික පාලක පුවරුව';

  @override
  String get addProduct => 'නව නිෂ්පාදනයක් එක් කරන්න';

  @override
  String get editProduct => 'නිෂ්පාදනය සංස්කරණය කරන්න';

  @override
  String get updateProduct => 'නිෂ්පාදනය යාවත්කාලීන කරන්න';

  @override
  String get myProducts => 'මගේ නිෂ්පාදන';

  @override
  String get manageProducts => 'නිෂ්පාදන කළමනාකරණය';

  @override
  String get purchaseRequests => 'මිලදී ගැනීමේ ඉල්ලීම්';

  @override
  String get ratingsReviews => 'ශ්‍රේණිගත කිරීම් සහ සමාලෝචන';

  @override
  String get browseProducts => 'නිෂ්පාදන බලන්න';

  @override
  String get myRequests => 'මගේ ඉල්ලීම්';

  @override
  String get notifications => 'දැනුම්දීම්';

  @override
  String get availability => 'ලබාගත හැකි බව';

  @override
  String get available => 'ලබාගත හැකිය';

  @override
  String get unavailable => 'ලබාගත නොහැක';

  @override
  String get productName => 'නිෂ්පාදනයේ නම';

  @override
  String get category => 'වර්ගය';

  @override
  String get price => 'මිල';

  @override
  String get quantity => 'ප්‍රමාණය';

  @override
  String get description => 'විස්තරය';

  @override
  String get farmerDetails => 'ගොවියාගේ විස්තර';

  @override
  String get sendRequest => 'මිලදී ගැනීමේ ඉල්ලීම යවන්න';

  @override
  String get accept => 'පිළිගන්න';

  @override
  String get reject => 'ප්‍රතික්ෂේප කරන්න';

  @override
  String get pending => 'බලාපොරොත්තුවෙන්';

  @override
  String get approved => 'අනුමතයි';

  @override
  String get helpSupport => 'උදව් සහ සහාය';

  @override
  String get about => 'GoviHub පිළිබඳව';

  @override
  String get darkMode => 'අඳුරු මාදිලිය';

  @override
  String get enableNotifications => 'දැනුම්දීම් සක්‍රිය කරන්න';

  @override
  String get chooseYourLanguage => 'ඔබගේ භාෂාව තෝරන්න';

  @override
  String get languageDescription => 'GoviHub සඳහා ඔබ කැමති භාෂාව තෝරන්න.';

  @override
  String get welcomeDescription =>
      'ගොවීන් සමඟ සෘජුව සම්බන්ධ වී නැවුම් නිෂ්පාදන මිලදී ගන්න.';

  @override
  String get noProducts => 'නිෂ්පාදන නොමැත';

  @override
  String get noRequests => 'ඉල්ලීම් නොමැත';

  @override
  String get submit => 'යොමු කරන්න';

  @override
  String get update => 'යාවත්කාලීන කරන්න';

  @override
  String get viewDetails => 'විස්තර බලන්න';

  @override
  String get rateFarmer => 'ගොවියා ශ්‍රේණිගත කරන්න';

  @override
  String get writeReview => 'සමාලෝචනයක් ලියන්න';

  @override
  String get totalProducts => 'මුළු නිෂ්පාදන';

  @override
  String get totalRequests => 'මුළු ඉල්ලීම්';

  @override
  String get onboardingTitle1 => 'GoviHub වෙත සාදරයෙන් පිළිගනිමු';

  @override
  String get onboardingDescription1 =>
      'ගොවීන් සමඟ සම්බන්ධ වී නැවුම් කෘෂිකාර්මික නිෂ්පාදන සොයාගන්න.';

  @override
  String get onboardingTitle2 => 'නැවුම් නිෂ්පාදන සෘජුවම';

  @override
  String get onboardingDescription2 =>
      'අතරමැදියන්ගෙන් තොරව ප්‍රදේශයේ ගොවීන්ගෙන්ම නැවුම් නිෂ්පාදන සොයාගන්න.';

  @override
  String get onboardingTitle3 => 'එකට දියුණුවෙමු';

  @override
  String get onboardingDescription3 =>
      'ගොවීන් සහ පාරිභෝගිකයන් අතර විශ්වාසදායක සම්බන්ධතා ගොඩනගමු.';

  @override
  String get farmerWelcome => 'ගොවි මහත්මයා, සාදරයෙන් පිළිගනිමු!';

  @override
  String get customerWelcome => 'සාදරයෙන් පිළිගනිමු!';

  @override
  String customerWelcomeNamed(String name) {
    return 'ආයුබෝවන්, $name!';
  }

  @override
  String get customerDashboardDescription =>
      'නැවුම් නිෂ්පාදන සොයා දේශීය ගොවීන් සමඟ සෘජුව සම්බන්ධ වන්න.';

  @override
  String get customerSearchHint => 'නැවුම් නිෂ්පාදන සොයන්න...';

  @override
  String get categories => 'කාණ්ඩ';

  @override
  String get allProducts => 'සියල්ල';

  @override
  String get myProfile => 'මගේ පැතිකඩ';

  @override
  String get quickActions => 'ඉක්මන් ක්‍රියාමාර්ග';

  @override
  String get recentRequests => 'මෑත ඉල්ලීම්';

  @override
  String get featuredProducts => 'විශේෂ නිෂ්පාදන';

  @override
  String get viewAll => 'සියල්ල බලන්න';

  @override
  String get perKg => 'කිලෝග්‍රෑමයකට';

  @override
  String get searchProducts => 'නිෂ්පාදන සොයන්න...';

  @override
  String get requestDate => 'ඉල්ලීමේ දිනය';

  @override
  String get status => 'තත්ත්වය';

  @override
  String get verifiedFarmer => 'තහවුරු කළ ගොවියා';

  @override
  String get emailSupport => 'විද්‍යුත් තැපැල් සහාය';

  @override
  String get phoneSupport => 'දුරකථන සහාය';

  @override
  String get workingHours => 'සේවා වේලාවන්';

  @override
  String get faq => 'නිතර අසන ප්‍රශ්න';

  @override
  String get accountQuestion => 'ගිණුමක් සාදාගන්නේ කෙසේද?';

  @override
  String get accountAnswer => 'Register තෝරා ඔබගේ තොරතුරු ඇතුළත් කරන්න.';

  @override
  String get contactFarmerQuestion => 'ගොවියෙකු සම්බන්ධ කරගන්නේ කෙසේද?';

  @override
  String get contactFarmerAnswer =>
      'නිෂ්පාදනයක් විවෘත කර මිලදී ගැනීමේ ඉල්ලීමක් යවන්න.';

  @override
  String get onlinePaymentQuestion => 'Online ගෙවීම් කළ හැකිද?';

  @override
  String get onlinePaymentAnswer =>
      'GoviHub හි මෙම අනුවාදයේ Online ගෙවීම් පහසුකම නොමැත.';

  @override
  String get aboutGoviHub => 'GoviHub පිළිබඳව';

  @override
  String get connectingFarmers => 'ගොවීන් සහ පාරිභෝගිකයන් සම්බන්ධ කිරීම';

  @override
  String get directMarketplace => 'සෘජු වෙළඳපොළ';

  @override
  String get directMarketplaceDescription =>
      'ගොවීන්ට තම කෘෂිකාර්මික නිෂ්පාදන ලැයිස්තුගත කළ හැකිය.';

  @override
  String get purchaseRequestsDescription =>
      'පාරිභෝගිකයන්ට ගොවීන් වෙත සෘජුවම ඉල්ලීම් යැවිය හැකිය.';

  @override
  String get ratingsReviewsDescription =>
      'පාරිභෝගිකයන්ට ගොවීන් ඇගයීමට සහ අදහස් දැක්වීමට හැකිය.';

  @override
  String get availabilityUpdates => 'භාණ්ඩ ලබාගත හැකි බව යාවත්කාලීන කිරීම';

  @override
  String get availabilityUpdatesDescription =>
      'ගොවීන්ට භාණ්ඩ ප්‍රමාණය සහ ලබාගත හැකි බව යාවත්කාලීන කළ හැකිය.';

  @override
  String get requestSent => 'මිලදී ගැනීමේ ඉල්ලීම සාර්ථකව යවන ලදී';

  @override
  String get selectRating => 'කරුණාකර ඇගයීමක් තෝරන්න';

  @override
  String get fillAllFields => 'සියලුම තොරතුරු පුරවන්න';

  @override
  String get passwordMismatch => 'මුරපද ගැළපෙන්නේ නැත';

  @override
  String get registrationSuccess => 'ලියාපදිංචි කිරීම සම්පූර්ණයි';

  @override
  String get sendSms => 'SMS කේතය යවන්න';

  @override
  String get resendSms => 'කේතය නැවත යවන්න';

  @override
  String get smsCode => 'තහවුරු කිරීමේ කේතය';

  @override
  String get verifyPhone => 'දුරකථනය තහවුරු කරන්න';

  @override
  String get validMobile =>
      'වලංගු ශ්‍රී ලාංකික ජංගම දුරකථන අංකයක් ඇතුළත් කරන්න';

  @override
  String get validEmail => 'වලංගු ඊමේල් ලිපිනයක් ඇතුළත් කරන්න';

  @override
  String get incorrectCredentials => 'ඊමේල් ලිපිනය හෝ මුරපදය වැරදියි';

  @override
  String get invalidSms => 'SMS කේතය වැරදියි';

  @override
  String get expiredSms => 'SMS කේතය කල් ඉකුත් වී ඇත. නව කේතයක් ඉල්ලන්න.';

  @override
  String get checkConnection =>
      'අන්තර්ජාල සම්බන්ධතාව පරීක්ෂා කර නැවත උත්සාහ කරන්න.';

  @override
  String get tooManyAttempts => 'උත්සාහ ගණන වැඩියි. පසුව නැවත උත්සාහ කරන්න.';

  @override
  String get authFailed => 'ඉල්ලීම සම්පූර්ණ කළ නොහැක. නැවත උත්සාහ කරන්න.';

  @override
  String get emailRegistered =>
      'මෙම ඊමේල් ලිපිනය දැනටමත් ලියාපදිංචි කර ඇත. පිවිසෙන්න.';

  @override
  String get passwordLength => 'අවම වශයෙන් අක්ෂර 6ක් භාවිත කරන්න';

  @override
  String get forgotPassword => 'මුරපදය අමතකද?';

  @override
  String get resetSent =>
      'මෙම ලිපිනයට ගිණුමක් තිබේ නම් මුරපදය යළි සැකසීමේ සබැඳියක් යවනු ඇත.';

  @override
  String get phoneSignIn => 'දුරකථනයෙන් පිවිසීම';

  @override
  String get emailSignIn => 'ඊමේල් මගින් පිවිසීම';

  @override
  String get completeProfile => 'ඔබගේ පැතිකඩ සම්පූර්ණ කරන්න';

  @override
  String get missingProfile =>
      'මෙම ගිණුමට තවම GoviHub පැතිකඩක් නැත. ඉදිරියට යාමට ලියාපදිංචිය සම්පූර්ණ කරන්න.';

  @override
  String get profileLoadFailed => 'ඔබගේ පැතිකඩ පූරණය කළ නොහැකි විය.';

  @override
  String get tryAgain => 'නැවත උත්සාහ කරන්න';

  @override
  String get optionalDistrict => 'දිස්ත්‍රික්කය (අත්‍යවශ්‍ය නැත)';

  @override
  String get optionalEmail => 'ඊමේල් ලිපිනය (අත්‍යවශ්‍ය නැත)';

  @override
  String get smsConsent =>
      'SMS තහවුරු කිරීම සඳහා මගේ දුරකථන අංකය Google වෙත යැවීමට එකඟ වෙමි.';

  @override
  String get phoneRegistered =>
      'මෙම දුරකථන අංකයට දැනටමත් ගිණුමක් ඇත. ඔබ ගිණුමට පිවිසී ඇත.';

  @override
  String get wrongAccount => 'මෙම ක්‍රියාවට අදාළ GoviHub ගිණුම අවශ්‍ය වේ.';

  @override
  String get phoneUnavailable =>
      'දුරකථනයෙන් පිවිසිය නොහැක. ඊමේල් භාවිත කරන්න හෝ පසුව උත්සාහ කරන්න.';

  @override
  String get vegetables => 'එළවළු';

  @override
  String get fruits => 'පලතුරු';

  @override
  String get grains => 'ධාන්‍ය';

  @override
  String get otherCategory => 'වෙනත්';

  @override
  String get measurementUnit => 'මිනුම් ඒකකය';

  @override
  String get district => 'දිස්ත්‍රික්කය';

  @override
  String get location => 'ස්ථානය';

  @override
  String get productLoadFailed => 'නිෂ්පාදන පූරණය කළ නොහැකි විය.';

  @override
  String get validQuantity => 'වලංගු ප්‍රමාණයක් ඇතුළත් කරන්න';

  @override
  String get validPrice => 'වලංගු මිලක් ඇතුළත් කරන්න';

  @override
  String get deleteProductQuestion => 'මෙම නිෂ්පාදනය වෙළඳපොළෙන් ඉවත් කරන්නද?';

  @override
  String get minimumQuantity => 'අවම ප්‍රමාණය';

  @override
  String get maximumUnitPrice => 'ඒකකයක උපරිම මිල';

  @override
  String get minimumUnitPrice => 'ඒකකයක අවම මිල';

  @override
  String get matchProducts => 'නිෂ්පාදන ගැළපීම';

  @override
  String get preferredDistrict => 'කැමති දිස්ත්‍රික්කය';

  @override
  String get matchesOnly => 'ගැළපෙන ප්‍රතිඵල පමණක් පෙන්වන්න';

  @override
  String get estimatedTotal => 'ඇස්තමේන්තුගත එකතුව';

  @override
  String get accepted => 'පිළිගත්';

  @override
  String get cancelled => 'අවලංගු කළ';

  @override
  String get quantityChanged =>
      'ප්‍රමාණය හෝ මිල වෙනස් වී ඇත. නිෂ්පාදනය නැවත විවෘත කරන්න.';

  @override
  String get markCompleted => 'සම්පූර්ණ ලෙස සලකුණු කරන්න';

  @override
  String get cancelRequest => 'ඉල්ලීම අවලංගු කරන්න';

  @override
  String get reportProduct => 'නිෂ්පාදනය වාර්තා කරන්න';

  @override
  String get reportUser => 'පරිශීලකයා වාර්තා කරන්න';

  @override
  String get reportReason => 'හේතුව';

  @override
  String get reportSent => 'වාර්තාව යොමු කරන ලදි';

  @override
  String get reviews => 'සමාලෝචන';

  @override
  String get noReviews => 'තවම සමාලෝචන නැත';

  @override
  String get noNotifications => 'තවම දැනුම්දීම් නැත';

  @override
  String get markRead => 'කියවූ ලෙස සලකුණු කරන්න';

  @override
  String get unread => 'නොකියවූ';

  @override
  String get productUnavailable => 'මෙම නිෂ්පාදනය තවදුරටත් නොමැත.';

  @override
  String get reviewExists => 'ඔබ මෙම මිලදී ගැනීම දැනටමත් සමාලෝචනය කර ඇත.';

  @override
  String get farmerProfile => 'ගොවි පැතිකඩ';

  @override
  String get rejected => 'ප්‍රතික්ෂේප කළ';

  @override
  String get completed => 'සම්පූර්ණ කළ';

  @override
  String get acceptRequest => 'ඉල්ලීම පිළිගන්න';

  @override
  String get rejectRequest => 'ඉල්ලීම ප්‍රතික්ෂේප කරන්න';

  @override
  String get appearance => 'පෙනුම';

  @override
  String get appearanceLight => 'ආලෝක ප්‍රකාරය';

  @override
  String get appearanceDark => 'අඳුරු ප්‍රකාරය';

  @override
  String get appearanceSystem => 'පද්ධති පෙරනිමිය';

  @override
  String get appearanceSaveFailed =>
      'පෙනුම සඳහා ඔබේ තේරීම සුරැකිය නොහැකි විය. නැවත උත්සාහ කරන්න.';
}
