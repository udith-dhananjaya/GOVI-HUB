import 'services/product_service.dart';
import 'services/purchase_request_service.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:govihub/l10n/app_localizations.dart';

import 'routes/app_routes.dart';
import 'services/language_service.dart';
import 'services/appearance_service.dart';
import 'services/auth_service.dart';
import 'services/user_profile_service.dart';
import 'screen/auth_session_screen.dart';
import 'screen/auth_feedback.dart';

import 'screen/splash_screen.dart';
import 'screen/onboarding_screen_1.dart';
import 'screen/onboarding_screen_2.dart';
import 'screen/onboarding_screen_3.dart';
import 'screen/role_selection_screen.dart';
import 'screen/login_screen.dart';
import 'screen/register_screen.dart';

import 'screen/farmer_dashboard.dart';
import 'screen/market_prices_screen.dart';
import 'screen/add_product.dart';
import 'screen/my_products.dart';
import 'screen/farmer_product_details.dart';
import 'screen/manage_requests.dart';
import 'screen/farmer_profile.dart';
import 'screen/ratings_reviews.dart';
import 'screen/edit_farmer_profile.dart';
import 'screen/notifications_screen.dart';
import 'screen/farmer_request_details.dart';

import 'screen/customer_dashboard.dart';
import 'screen/browse_products.dart';
import 'screen/customer_product_details.dart';
import 'screen/purchase_request.dart';
import 'screen/my_requests.dart';
import 'screen/request_details.dart';
import 'screen/farmer_details.dart';
import 'screen/customer_profile.dart';
import 'screen/customer_notifications.dart';
import 'screen/edit_customer_profile.dart';
import 'screen/rate_farmer.dart';

import 'screen/settings_screen.dart';
import 'screen/language_settings_screen.dart';
import 'screen/help_support.dart';
import 'screen/about_screen.dart';
import 'widgets/govihub_theme.dart';

import 'package:firebase_core/firebase_core.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  var appearance = ThemeMode.system;
  try {
    appearance = await AppearanceService.load();
  } catch (_) {
    debugPrint('Could not restore the saved appearance preference.');
  }
  runApp(GoviHubApp(auth: AuthService(), initialThemeMode: appearance));
}

class GoviHubApp extends StatefulWidget {
  const GoviHubApp({
    super.key,
    this.auth,
    this.initialThemeMode = ThemeMode.system,
  });

  final AuthService? auth;
  final ThemeMode initialThemeMode;

  @override
  State<GoviHubApp> createState() => _GoviHubAppState();
}

class _GoviHubAppState extends State<GoviHubApp> {
  Locale _locale = const Locale('en');
  late final AuthService _auth = widget.auth ?? AuthService();
  UserProfile? _profile;
  bool _signingOut = false;
  late final _appearance = ValueNotifier(widget.initialThemeMode);

  Future<void> _changeAppearance(ThemeMode mode) async {
    final previous = _appearance.value;
    setState(() => _appearance.value = mode);
    try {
      await AppearanceService.save(mode);
    } catch (_) {
      if (mounted && _appearance.value == mode) {
        setState(() => _appearance.value = previous);
      }
      rethrow;
    }
  }

  @override
  void dispose() {
    _appearance.dispose();
    super.dispose();
  }

  void _showSession(User user) {
    _profile = null;
    navigatorKey.currentState!.pushNamedAndRemoveUntil(
      AppRoutes.session,
      (_) => false,
    );
  }

  void _openDashboard(UserProfile profile) {
    _profile = profile;
    navigatorKey.currentState!.pushNamedAndRemoveUntil(
      profile.role == UserRole.farmer
          ? AppRoutes.farmerDashboard
          : AppRoutes.customerDashboard,
      (_) => false,
    );
  }

  MaterialPageRoute<void> _welcomeRoute() => MaterialPageRoute(
    builder: (_) => SplashScreen(
      onContinue: () => navigatorKey.currentState!.pushReplacementNamed(
        AppRoutes.onboarding1,
      ),
    ),
  );

  void _showWelcome() {
    _profile = null;
    navigatorKey.currentState!.pushNamedAndRemoveUntil(
      AppRoutes.welcome,
      (_) => false,
    );
  }

  Future<void> _logout() async {
    if (_signingOut) return;
    _signingOut = true;
    try {
      await _auth.signOut();
      if (mounted) _showWelcome();
    } catch (error) {
      final routeContext = navigatorKey.currentContext;
      if (routeContext != null && routeContext.mounted) {
        final labels = AppLocalizations.of(routeContext)!;
        ScaffoldMessenger.of(routeContext).showSnackBar(
          SnackBar(content: Text(authErrorMessage(labels, error))),
        );
      }
    } finally {
      _signingOut = false;
    }
  }

  Widget _session({bool restore = false}) => AuthSessionScreen(
    auth: _auth,
    restore: restore,
    onSignedOut: _showWelcome,
    onProfile: _openDashboard,
    onLogout: _logout,
  );

  LoginScreen _login() => LoginScreen(
    auth: _auth,
    onRegister: () =>
        navigatorKey.currentState!.pushNamed(AppRoutes.roleSelection),
    onAuthenticated: _showSession,
  );

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final savedLocale = await LanguageService.getSavedLanguage();

    if (!mounted) return;

    setState(() {
      _locale = savedLocale;
    });
  }

  Future<void> _changeLanguage(Locale locale) async {
    await LanguageService.saveLanguage(locale.languageCode);

    if (!mounted) return;

    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'GoviHub',
      theme: goviHubLightTheme,
      darkTheme: goviHubDarkTheme,
      themeMode: _appearance.value,

      locale: _locale,

      supportedLocales: const [Locale('en'), Locale('si'), Locale('ta')],

      localizationsDelegates: AppLocalizations.localizationsDelegates,

      initialRoute: AppRoutes.splash,

      onGenerateRoute: (settings) {
        final route = settings.name;
        final requiredRole = AppRoutes.farmerRoutes.contains(route)
            ? UserRole.farmer
            : AppRoutes.customerRoutes.contains(route)
            ? UserRole.customer
            : null;
        final profile = _profile;
        if (requiredRole != null &&
            (profile?.role != requiredRole ||
                profile?.uid != _auth.currentUser?.uid)) {
          return MaterialPageRoute(
            builder: (context) => profile == null
                ? _login()
                : Scaffold(
                    body: Center(
                      child: Text(AppLocalizations.of(context)!.wrongAccount),
                    ),
                  ),
          );
        }
        switch (route) {
          // SPLASH
          case AppRoutes.splash:
            if (widget.auth != null) {
              return MaterialPageRoute(builder: (_) => _session(restore: true));
            }
            return _welcomeRoute();
          case AppRoutes.welcome:
            return _welcomeRoute();
          case AppRoutes.session:
            return MaterialPageRoute(builder: (_) => _session());

          // ONBOARDING 1
          case AppRoutes.onboarding1:
            return MaterialPageRoute(
              builder: (_) => OnboardingScreen1(
                onNext: () {
                  navigatorKey.currentState!.pushNamed(AppRoutes.onboarding2);
                },
              ),
            );

          // ONBOARDING 2
          case AppRoutes.onboarding2:
            return MaterialPageRoute(
              builder: (_) => OnboardingScreen2(
                onNext: () {
                  navigatorKey.currentState!.pushNamed(AppRoutes.onboarding3);
                },
                onBack: () {
                  navigatorKey.currentState!.pop();
                },
              ),
            );

          // ONBOARDING 3
          case AppRoutes.onboarding3:
            return MaterialPageRoute(
              builder: (_) => OnboardingScreen3(
                onGetStarted: () {
                  navigatorKey.currentState!.pushReplacementNamed(
                    AppRoutes.roleSelection,
                  );
                },
                onBack: () {
                  navigatorKey.currentState!.pop();
                },
              ),
            );

          // ROLE SELECTION
          case AppRoutes.roleSelection:
            return MaterialPageRoute(
              builder: (_) => RoleSelectionScreen(
                onLogin: () =>
                    navigatorKey.currentState!.pushNamed(AppRoutes.login),
                onFarmer: () {
                  navigatorKey.currentState!.pushNamed(
                    AppRoutes.register,
                    arguments: 'farmer',
                  );
                },
                onCustomer: () {
                  navigatorKey.currentState!.pushNamed(
                    AppRoutes.register,
                    arguments: 'customer',
                  );
                },
              ),
            );

          case AppRoutes.login:
            return MaterialPageRoute(builder: (_) => _login());

          case AppRoutes.register:
            final role = settings.arguments == 'farmer' ? 'farmer' : 'customer';
            return MaterialPageRoute(
              builder: (_) => RegisterScreen(
                role: role,
                auth: _auth,
                onLogin: () =>
                    navigatorKey.currentState!.pushNamed(AppRoutes.login),
                onAuthenticated: _showSession,
                onLogout: _logout,
              ),
            );

          // FARMER DASHBOARD
          case AppRoutes.farmerDashboard:
            return MaterialPageRoute(
              builder: (_) => FarmerDashboard(farmerName: profile?.fullName),
            );

          case AppRoutes.marketPrices:
            return MaterialPageRoute(
              builder: (_) => const MarketPricesScreen(),
            );

          case AppRoutes.addProduct:
            return AddProductScreen.route(settings);

          case AppRoutes.myProducts:
            return MaterialPageRoute(builder: (_) => const MyProductsScreen());

          case AppRoutes.farmerProductDetails:
            return MaterialPageRoute(
              builder: (_) =>
                  FarmerProductDetails(productId: settings.arguments as String),
            );

          case AppRoutes.manageRequests:
            return MaterialPageRoute(
              builder: (_) => const ManageRequestsScreen(),
            );

          case AppRoutes.farmerProfile:
            return MaterialPageRoute(
              builder: (_) => FarmerProfileScreen(onLogout: _logout),
            );

          case AppRoutes.ratingsReviews:
            return MaterialPageRoute(
              builder: (_) => const RatingsReviewsScreen(),
            );

          case AppRoutes.editFarmerProfile:
            return MaterialPageRoute(
              builder: (_) => EditFarmerProfileScreen(
                profile: settings.arguments as UserProfile,
              ),
            );

          case AppRoutes.farmerNotifications:
            return MaterialPageRoute(
              builder: (_) => const NotificationsScreen(),
            );

          case AppRoutes.farmerRequestDetails:
            final requestId = settings.arguments as String;

            return MaterialPageRoute(
              builder: (_) => FarmerRequestDetailsScreen(requestId: requestId),
            );

          // CUSTOMER DASHBOARD
          case AppRoutes.customerDashboard:
            return MaterialPageRoute(
              builder: (_) =>
                  CustomerDashboard(customerName: profile?.fullName),
            );

          case AppRoutes.browseProducts:
          case AppRoutes.matchProducts:
            final arguments = settings.arguments;
            return MaterialPageRoute(
              builder: (_) => BrowseProductsScreen(
                matching: settings.name == AppRoutes.matchProducts,
                arguments: arguments is BrowseProductsArguments
                    ? arguments
                    : null,
              ),
            );

          case AppRoutes.customerProductDetails:
            return MaterialPageRoute(
              builder: (_) => CustomerProductDetailsScreen(
                productId: settings.arguments as String,
              ),
            );

          case AppRoutes.purchaseRequest:
            final product = settings.arguments as Product;

            return MaterialPageRoute(
              builder: (_) => PurchaseRequestScreen(product: product),
            );

          case AppRoutes.myRequests:
            return MaterialPageRoute(builder: (_) => const MyRequestsScreen());

          case AppRoutes.requestDetails:
            final requestId = settings.arguments as String;

            return MaterialPageRoute(
              builder: (_) => RequestDetailsScreen(requestId: requestId),
            );

          case AppRoutes.farmerDetails:
            return MaterialPageRoute(
              builder: (_) =>
                  FarmerDetailsScreen(farmerUid: settings.arguments as String),
            );

          case AppRoutes.customerProfile:
            return MaterialPageRoute(
              builder: (_) => CustomerProfileScreen(onLogout: _logout),
            );

          case AppRoutes.customerNotifications:
            return MaterialPageRoute(
              builder: (_) => const CustomerNotificationsScreen(),
            );

          case AppRoutes.editCustomerProfile:
            return MaterialPageRoute(
              builder: (_) => EditCustomerProfileScreen(
                profile: settings.arguments as UserProfile,
              ),
            );

          case AppRoutes.rateFarmer:
            return MaterialPageRoute(
              builder: (_) => RateFarmerScreen(
                request: settings.arguments as PurchaseRequest,
              ),
            );

          // COMMON SCREENS
          case AppRoutes.settings:
            return MaterialPageRoute(
              builder: (_) => SettingsScreen(
                onLogout: _logout,
                profile: profile,
                appearance: _appearance,
                onAppearanceChanged: _changeAppearance,
              ),
            );

          case AppRoutes.languageSettings:
            return MaterialPageRoute(
              builder: (_) => LanguageSettingsScreen(
                currentLocale: _locale,
                onLanguageChanged: _changeLanguage,
              ),
            );

          case AppRoutes.helpSupport:
            return MaterialPageRoute(builder: (_) => const HelpSupportScreen());

          case AppRoutes.about:
            return MaterialPageRoute(builder: (_) => const AboutScreen());

          default:
            return MaterialPageRoute(
              builder: (_) =>
                  const Scaffold(body: Center(child: Text('Page Not Found'))),
            );
        }
      },
    );
  }
}
