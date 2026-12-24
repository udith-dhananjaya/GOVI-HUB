import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/l10n/app_localizations.dart';
import 'package:govihub/main.dart';
import 'package:govihub/routes/app_routes.dart';
import 'package:govihub/screen/customer_dashboard.dart';
import 'package:govihub/screen/farmer_dashboard.dart';
import 'package:govihub/screen/login_screen.dart';
import 'package:govihub/screen/marketplace_widgets.dart';
import 'package:govihub/screen/settings_screen.dart';
import 'package:govihub/screen/splash_screen.dart';
import 'package:govihub/services/appearance_service.dart';
import 'package:govihub/services/auth_service.dart';
import 'package:govihub/services/market_price_service.dart';
import 'package:govihub/services/product_service.dart';
import 'package:govihub/widgets/app_background.dart';
import 'package:govihub/widgets/govihub_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const listing = Product(
  id: 'tomato',
  ownerUid: 'farmer',
  name: 'Tomato',
  category: ProductCategory.vegetables,
  unit: ProductUnit.kg,
  quantityMilli: 3500,
  priceCents: 42500,
  district: 'Matale',
  location: 'Dambulla',
  description: '',
  available: true,
);

Widget themed(
  Widget child,
  ThemeMode mode, {
  String locale = 'en',
  double scale = 1,
}) => MaterialApp(
  theme: goviHubLightTheme,
  darkTheme: goviHubDarkTheme,
  themeMode: mode,
  locale: Locale(locale),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: child,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'missing preference follows system and explicit modes persist',
    () async {
      expect(await AppearanceService.load(), ThemeMode.system);
      for (final mode in [ThemeMode.dark, ThemeMode.light, ThemeMode.system]) {
        await AppearanceService.save(mode);
        final preferences = await SharedPreferences.getInstance();
        await preferences.reload();
        expect(
          preferences.getString(AppearanceService.preferenceKey),
          mode.name,
        );
        expect(await AppearanceService.load(), mode);
      }
    },
  );

  testWidgets(
    'Settings applies dark immediately on the same route and restores it at startup',
    (tester) async {
      await tester.pumpWidget(const GoviHubApp());
      await tester.pumpAndSettle();
      final navigator = navigatorKey.currentState!;
      navigator.pushNamed(AppRoutes.settings);
      await tester.pumpAndSettle();
      final settings = find.byType(SettingsScreen);
      final l10n = AppLocalizations.of(tester.element(settings))!;
      final settingsRoute = ModalRoute.of(tester.element(settings));
      await tester.tap(find.text(l10n.appearanceSystem));
      await tester.pumpAndSettle();
      final group = tester.widget<RadioGroup<ThemeMode>>(
        find.byType(RadioGroup<ThemeMode>),
      );
      expect(group.groupValue, ThemeMode.system);
      await tester.tap(find.text(l10n.appearanceDark));
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(settings)).brightness, Brightness.dark);
      expect(ModalRoute.of(tester.element(settings)), same(settingsRoute));
      expect(navigatorKey.currentState, same(navigator));
      expect(find.text(l10n.appearanceDark), findsOneWidget);
      expect(await AppearanceService.load(), ThemeMode.dark);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        GoviHubApp(initialThemeMode: await AppearanceService.load()),
      );
      expect(
        Theme.of(tester.element(find.byType(SplashScreen))).brightness,
        Brightness.dark,
      );
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'System Default follows platform brightness while Light remains fixed',
    (tester) async {
      final dispatcher = tester.binding.platformDispatcher;
      dispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(const GoviHubApp());
      await tester.pumpAndSettle();
      final splash = find.byType(SplashScreen);
      expect(Theme.of(tester.element(splash)).brightness, Brightness.light);
      dispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(splash)).brightness, Brightness.dark);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        const GoviHubApp(initialThemeMode: ThemeMode.light),
      );
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(splash)).brightness, Brightness.light);
    },
  );

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('dashboards and product cards render in ${mode.name}', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 930));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final dark = mode == ThemeMode.dark;
      await tester.pumpWidget(
        themed(
          FarmerDashboard(
            farmerName: 'Nimal',
            requests: Stream.value([]),
            marketPricesLoader: ({required refresh}) async =>
                const MarketPrices([], cached: false),
          ),
          mode,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Welcome, Nimal'), findsOneWidget);
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        dark ? const Color(0xFF101B14) : const Color(0xFFF5F9F3),
      );
      final background = tester.widget<Stack>(
        find
            .descendant(
              of: find.byType(AppBackground),
              matching: find.byType(Stack),
            )
            .first,
      );
      expect(
        background.children.any(
          (child) => child is ColoredBox && child.color.a < 1,
        ),
        dark,
      );

      await tester.pumpWidget(
        themed(
          CustomerDashboard(
            customerName: 'Udith',
            products: Stream.value([listing]),
          ),
          mode,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Welcome, Udith!'), findsOneWidget);
      expect(find.text('Tomato'), findsOneWidget);
      final price = tester.widget<Text>(find.textContaining('425.00').first);
      expect(
        price.style?.color,
        dark ? const Color(0xFF9FDBA4) : const Color(0xFF185A2B),
      );
      await tester.pumpWidget(
        themed(
          Scaffold(
            body: MarketplaceProductCard(product: listing, onTap: () {}),
          ),
          mode,
        ),
      );
      await tester.pumpAndSettle();
      final availability = tester.element(
        find.byType(ProductAvailabilityBadge).first,
      );
      expect(availability.isDark, dark);
      expect(tester.takeException(), isNull);
    });

    testWidgets('login fields and validation render in ${mode.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          LoginScreen(
            auth: AuthService(),
            onRegister: () {},
            onAuthenticated: (_) {},
          ),
          mode,
        ),
      );
      await tester.pumpAndSettle();
      final email = tester.widget<TextField>(find.byType(TextField).first);
      expect(
        email.decoration?.fillColor,
        mode == ThemeMode.dark
            ? const Color(0xFF1C2B21)
            : const Color(0xFFF8FBF7),
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(LoginScreen)),
      )!;
      final submit = find.widgetWithText(FilledButton, l10n.login);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text(l10n.validEmail), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in ['en', 'si', 'ta']) {
    testWidgets('Appearance options fit 200 percent text in $language', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final mode = ValueNotifier(ThemeMode.dark);
      addTearDown(mode.dispose);
      await tester.pumpWidget(
        themed(
          SettingsScreen(
            onLogout: () async {},
            appearance: mode,
            onAppearanceChanged: (value) async => mode.value = value,
          ),
          ThemeMode.dark,
          locale: language,
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(SettingsScreen)),
      )!;
      final appearance = find.text(l10n.appearanceDark);
      await tester.ensureVisible(appearance);
      await tester.tap(appearance);
      await tester.pumpAndSettle();
      expect(find.text(l10n.appearanceLight), findsOneWidget);
      expect(find.text(l10n.appearanceSystem), findsOneWidget);
      expect(
        tester
            .widget<RadioGroup<ThemeMode>>(find.byType(RadioGroup<ThemeMode>))
            .groupValue,
        ThemeMode.dark,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
