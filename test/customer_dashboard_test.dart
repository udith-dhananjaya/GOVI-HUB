import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/l10n/app_localizations.dart';
import 'package:govihub/routes/app_routes.dart';
import 'package:govihub/screen/browse_products.dart';
import 'package:govihub/screen/marketplace_widgets.dart';
import 'package:govihub/screen/customer_dashboard.dart';
import 'package:govihub/screen/product_widgets.dart';
import 'package:govihub/services/product_service.dart';
import 'package:govihub/widgets/app_background.dart';
import 'package:govihub/widgets/customer_welcome_banner.dart';
import 'package:material_ui/material_ui.dart';

Product _listing(
  String id,
  String name,
  ProductCategory category, {
  bool available = true,
  int quantityMilli = 3500,
}) => Product(
  id: id,
  ownerUid: 'farmer',
  name: name,
  category: category,
  unit: ProductUnit.kg,
  quantityMilli: quantityMilli,
  priceCents: 42500,
  district: 'Matale',
  location: 'Dambulla',
  description: '',
  available: available,
);

final _listings = [
  _listing('tomato', 'Tomato', ProductCategory.vegetables),
  _listing('mango', 'අඹ', ProductCategory.fruits),
  _listing('rice', 'அரிசி', ProductCategory.grains),
  _listing('sold', 'Sold out', ProductCategory.vegetables, quantityMilli: 0),
  _listing('paused', 'Paused', ProductCategory.vegetables, available: false),
];

Widget _app({
  Stream<List<Product>>? products,
  String? name = ' Udith ',
  String language = 'en',
  double scale = 1,
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: Locale(language),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: CustomerDashboard(
    customerName: name,
    products: products ?? Stream.value(_listings),
  ),
  onGenerateRoute: (settings) => MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => switch (settings.name) {
      AppRoutes.browseProducts ||
      AppRoutes.matchProducts => BrowseProductsScreen(
        matching: settings.name == AppRoutes.matchProducts,
        arguments: settings.arguments as BrowseProductsArguments,
      ),
      _ => Scaffold(body: Text('${settings.name}:${settings.arguments ?? ''}')),
    },
  ),
);

Future<void> _size(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator)).pop();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'shows the customer greeting, live listing data, categories and photo fallback',
    (tester) async {
      await _size(tester, const Size(390, 950));
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      expect(find.byType(AppBackground), findsOneWidget);
      expect(find.byType(CustomerWelcomeBanner), findsOneWidget);
      expect(find.text('Customer Dashboard'), findsOneWidget);
      expect(find.text('Welcome, Udith!'), findsOneWidget);
      expect(find.text('Featured Products'), findsOneWidget);
      expect(find.text('Sold out'), findsNothing);
      expect(find.text('Paused'), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('tomato'))).dy,
        tester.getTopLeft(find.byKey(const ValueKey('mango'))).dy,
      );
      final tomato = find.byKey(const ValueKey('tomato'));
      expect(
        find.descendant(of: tomato, matching: find.byType(ProductImage)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tomato, matching: find.byIcon(Icons.eco)),
        findsOneWidget,
      );
      for (final value in [
        'LKR 425.00 / kg',
        'Quantity: 3.5 kg',
        'Dambulla, Matale',
        'Available',
      ]) {
        expect(
          find.descendant(of: tomato, matching: find.text(value)),
          findsOneWidget,
        );
      }
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Fruits'));
      expect(find.text('Tomato'), findsNothing);
      expect(find.text('අඹ'), findsOneWidget);
      await _tap(tester, find.text('අඹ'));
      expect(
        find.text('${AppRoutes.customerProductDetails}:mango'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'customer actions, View All and bottom navigation keep their routes',
    (tester) async {
      await _size(tester, const Size(390, 850));
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip('Notifications'));
      expect(find.text('${AppRoutes.customerNotifications}:'), findsOneWidget);
      await _back(tester);
      await _tap(tester, find.byTooltip('Settings'));
      expect(find.text('${AppRoutes.settings}:'), findsOneWidget);
      await _back(tester);
      for (final (label, route) in [
        ('My Requests', AppRoutes.myRequests),
        ('My Profile', AppRoutes.customerProfile),
      ]) {
        await _tap(tester, find.text(label));
        expect(find.text('$route:'), findsOneWidget);
        await _back(tester);
      }
      await _tap(tester, find.text('Browse Products'));
      expect(find.byType(BrowseProductsScreen), findsOneWidget);
      await _back(tester);
      await _tap(tester, find.byIcon(Icons.manage_search));
      expect(
        tester
            .widget<BrowseProductsScreen>(find.byType(BrowseProductsScreen))
            .matching,
        isTrue,
      );
      await _back(tester);
      await _tap(tester, find.text('View All'));
      expect(find.text('Tomato'), findsOneWidget);
      await _back(tester);
      final navigation = find.byType(BottomNavigationBar);
      await _tap(
        tester,
        find.descendant(of: navigation, matching: find.text('Products')),
      );
      expect(find.byType(BrowseProductsScreen), findsOneWidget);
      await _back(tester);
      await _tap(
        tester,
        find.descendant(of: navigation, matching: find.text('Requests')),
      );
      expect(find.text('${AppRoutes.myRequests}:'), findsOneWidget);
      await _back(tester);
      await _tap(
        tester,
        find.descendant(of: navigation, matching: find.text('Profile')),
      );
      expect(find.text('${AppRoutes.customerProfile}:'), findsOneWidget);
    },
  );

  testWidgets(
    'search opens the real browse filter and keeps one live product feed',
    (tester) async {
      var subscriptions = 0;
      final controller = StreamController<List<Product>>(
        onListen: () => subscriptions++,
      );
      addTearDown(controller.close);
      await tester.pumpWidget(_app(products: controller.stream));
      controller.add(_listings);
      await tester.pumpAndSettle();
      for (final (query, result, excluded) in [
        (' TOM ', 'Tomato', 'අඹ'),
        ('අඹ', 'අඹ', 'Tomato'),
        ('அரிசி', 'அரிசி', 'Tomato'),
      ]) {
        await tester.enterText(find.byType(TextField), query);
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TextFormField>(find.byType(TextFormField))
              .controller!
              .text,
          query.trim(),
        );
        expect(
          find.widgetWithText(MarketplaceProductCard, result),
          findsOneWidget,
        );
        expect(find.text(excluded), findsNothing);
        if (query == ' TOM ') {
          controller.add([
            ..._listings,
            _listing('new', 'Tomatillo', ProductCategory.vegetables),
          ]);
          await tester.pumpAndSettle();
          expect(find.text('Tomatillo'), findsOneWidget);
        }
        await _back(tester);
      }
      expect(subscriptions, 1);
    },
  );

  testWidgets(
    'renders loading, empty and error states with a generic greeting',
    (tester) async {
      final controller = StreamController<List<Product>>();
      addTearDown(controller.close);
      await tester.pumpWidget(_app(name: ' ', products: controller.stream));
      final loading = find.byType(LinearProgressIndicator);
      expect(find.text('Welcome!'), findsOneWidget);
      expect(loading, findsOneWidget);
      controller.add(const []);
      await tester.pumpAndSettle();
      expect(loading, findsNothing);
      expect(find.text('No products available'), findsOneWidget);
      controller.addError(StateError('offline'));
      await tester.pumpAndSettle();
      expect(find.text('Could not load products.'), findsOneWidget);
    },
  );

  for (final language in ['en', 'si', 'ta']) {
    testWidgets(
      'customer layout fits a narrow screen at 200% text in $language',
      (tester) async {
        await _size(tester, const Size(320, 720));
        await tester.pumpWidget(_app(language: language, scale: 2));
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(CustomerDashboard)),
        )!;
        expect(find.text(l10n.customerDashboard), findsOneWidget);
        expect(find.text(l10n.customerWelcomeNamed('Udith')), findsOneWidget);
        final match = find.text(l10n.matchProducts);
        await tester.ensureVisible(match);
        await tester.pumpAndSettle();
        expect(match.hitTestable(), findsOneWidget);
        await tester.ensureVisible(find.text(l10n.featuredProducts));
        await tester.pumpAndSettle();
        expect(find.text(l10n.featuredProducts).hitTestable(), findsOneWidget);
        expect(
          tester.getTopLeft(find.byKey(const ValueKey('tomato'))).dy,
          lessThan(tester.getTopLeft(find.byKey(const ValueKey('mango'))).dy),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
