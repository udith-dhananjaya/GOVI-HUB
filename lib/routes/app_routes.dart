class AppRoutes {
  static const String splash = '/';

  static const String welcome = '/welcome';
  static const String session = '/session';

  // Authentication
  static const String onboarding1 = '/onboarding-1';
  static const String onboarding2 = '/onboarding-2';
  static const String onboarding3 = '/onboarding-3';
  static const String roleSelection = '/role-selection';
  static const String login = '/login';
  static const String register = '/register';

  // Farmer
  static const String farmerDashboard = '/farmer-dashboard';
  static const String marketPrices = '/market-prices';
  static const String addProduct = '/add-product';
  static const String myProducts = '/my-products';
  static const String farmerProductDetails = '/farmer-product-details';
  static const String manageRequests = '/manage-requests';
  static const String farmerProfile = '/farmer-profile';
  static const String ratingsReviews = '/ratings-reviews';
  static const String editFarmerProfile = '/edit-farmer-profile';
  static const String farmerNotifications = '/farmer-notifications';
  static const String farmerRequestDetails = '/farmer-request-details';

  // Customer
  static const String customerDashboard = '/customer-dashboard';
  static const String matchProducts = '/match-products';
  static const String browseProducts = '/browse-products';
  static const String customerProductDetails = '/customer-product-details';
  static const String purchaseRequest = '/purchase-request';
  static const String myRequests = '/my-requests';
  static const String requestDetails = '/request-details';
  static const String farmerDetails = '/farmer-details';
  static const String customerProfile = '/customer-profile';
  static const String customerNotifications = '/customer-notifications';
  static const String editCustomerProfile = '/edit-customer-profile';
  static const String rateFarmer = '/rate-farmer';

  static const farmerRoutes = {
    farmerDashboard,
    marketPrices,
    addProduct,
    myProducts,
    farmerProductDetails,
    manageRequests,
    farmerProfile,
    ratingsReviews,
    editFarmerProfile,
    farmerNotifications,
    farmerRequestDetails,
  };
  static const customerRoutes = {
    customerDashboard,
    browseProducts,
    matchProducts,
    customerProductDetails,
    purchaseRequest,
    myRequests,
    requestDetails,
    farmerDetails,
    customerProfile,
    customerNotifications,
    editCustomerProfile,
    rateFarmer,
  };

  // Shared
  static const String settings = '/settings';
  static const String languageSettings = '/language-settings';
  static const String helpSupport = '/help-support';
  static const String about = '/about';
}
