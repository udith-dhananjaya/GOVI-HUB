import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/l10n/app_localizations.dart';
import 'package:govihub/routes/app_routes.dart';
import 'package:govihub/screen/add_product.dart';
import 'package:govihub/screen/market_prices_screen.dart';
import 'package:govihub/services/market_price_service.dart';
import 'package:govihub/services/product_service.dart';

Map<String, Object> observation(String date, int low, int high) => {
  'date': date,
  'published': date,
  'low': low,
  'high': high,
  'url': 'https://www.cbsl.gov.lk/',
};

MarketSeries series(
  MarketProduct product, {
  String unit = 'kg',
  String kind = 'wholesale',
  String district = 'Matale',
}) => MarketSeries.fromMap({
  'market': 'Test Market',
  'district': district,
  'source': 'CBSL',
  'unit': unit,
  'kind': kind,
  'history': [
    observation('2026-12-15', 12000, 14000),
    observation('2026-12-12', 10000, 12000),
    observation('2026-12-05', 9000, 9000),
  ],
}, product);

Widget marketApp(
  Widget home, {
  Map<String, WidgetBuilder> routes = const {},
  Locale locale = const Locale('en'),
  double scale = 1,
}) => MaterialApp(
  home: home,
  routes: routes,
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
);

Future<void> tapMarket(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  expect(finder.hitTestable(), findsOneWidget);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MarketCatalog catalog;
  setUpAll(() async {
    catalog = MarketCatalog.fromJson(
      await rootBundle.loadString('assets/market_products.json'),
    );
  });

  test('rejects invalid Base64 and unsupported demo snapshots', () {
    expect(() => MarketPrices.fromDemo('!', catalog), throwsFormatException);
    final invalidSchema = base64Encode(utf8.encode('{"schema":2,"series":[]}'));
    expect(
      () => MarketPrices.fromDemo(invalidSchema, catalog),
      throwsFormatException,
    );
  });

  const demo = String.fromEnvironment('GOVIHUB_PRICE_DEMO');

  test('reads the supplied historical snapshot without Firestore', () async {
    final prices = await MarketPriceService().load();
    expect(prices.isDemo, isTrue);
    expect(prices.series, hasLength(8));
    final rows = prices.series.where(
      (item) => item.kind == MarketPriceKind.wholesale,
    );
    expect(
      {
        for (final row in rows)
          row.product.id: (row.current.midpointCents, row.change),
      },
      {
        'tomato': (42500, 5000),
        'carrot': (35000, -2500),
        'cabbage': (21000, 2000),
        'beans': (41500, -6000),
      },
    );
    for (final row in prices.series) {
      expect(row.market, 'Dambulla');
      expect(row.week.map((entry) => entry.date), [
        DateTime.utc(2026, 1, 6),
        DateTime.utc(2026, 1, 5),
      ]);
    }
  }, skip: demo.isEmpty);

  testWidgets(
    'demo shows dashboard trends and the two designs using reported dates',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(760, 1550));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final data = await tester.runAsync(() => MarketPriceService().load());
      final prices = data!;
      await tester.pumpWidget(
        marketApp(
          Scaffold(
            body: SingleChildScrollView(
              child: FarmerMarketPrices(
                loader: ({required refresh}) async => prices,
              ),
            ),
          ),
          routes: {
            AppRoutes.marketPrices: (_) => MarketPricesScreen(
              loader: ({required refresh}) async => prices,
            ),
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Demo Data'), findsOneWidget);
      expect(find.text('LKR 425.00 / kg'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_upward), findsNWidgets(2));
      expect(find.byIcon(Icons.arrow_downward), findsNWidgets(2));
      await tapMarket(tester, find.text('View All Prices'));
      expect(find.text('Daily Market Prices'), findsOneWidget);
      expect(find.text('Demo Data'), findsOneWidget);
      final catalogTomato = catalog.products['tomato']!;
      final tomatoCard = find.descendant(
        of: find.byType(MarketPriceComparisonCard),
        matching: find.text('Tomato'),
      );
      for (final alias in catalogTomato.names.values) {
        await tester.enterText(find.byType(TextField), alias);
        await tester.pumpAndSettle();
        expect(find.byType(MarketPriceComparisonCard), findsOneWidget);
        expect(tomatoCard, findsOneWidget);
      }
      expect(find.text('Rs. 425'), findsOneWidget);
      expect(find.text('Rs. 375'), findsOneWidget);
      expect(find.text('Up Rs. 50'), findsOneWidget);
      expect(find.text('06 Jan 2026'), findsOneWidget);
      expect(find.text('05 Jan 2026'), findsOneWidget);
      await tapMarket(tester, find.text('Retail'));
      expect(find.text('Rs. 455'), findsOneWidget);
      expect(find.text('Rs. 425'), findsNothing);
      await tapMarket(tester, find.text('Wholesale'));
      expect(find.text('Rs. 425'), findsOneWidget);
    },
    skip: demo.isEmpty,
  );

  testWidgets('demo reference leaves the farmer selling price editable', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.runAsync(() => MarketPriceService.instance.load());
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AddProductScreen(),
      ),
    );
    await tester.pumpAndSettle();
    Finder field(String label) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
    final priceField = field('Your Selling Price (LKR)');
    final nameField = field('Product Name');
    await tester.enterText(priceField, '500.25');
    await tester.pumpAndSettle();
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Tomato');
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(nameField).controller!.text, 'Tomato');
    await tester.ensureVisible(find.byType(ProductMarketReference));
    final catalogBuilder = find.byType(FutureBuilder<MarketCatalog>);
    expect(catalogBuilder, findsOneWidget);
    await tester.runAsync(() async {
      final loaded = await tester
          .widget<FutureBuilder<MarketCatalog>>(catalogBuilder)
          .future!;
      expect(loaded.match('Tomato')?.id, 'tomato');
    });
    await tester.pumpAndSettle();
    expect(find.text('Market Reference Price'), findsOneWidget);
    expect(find.text('Demo Data'), findsOneWidget);
    expect(find.text('LKR 425.00 / kg'), findsOneWidget);
    expect(tester.widget<TextField>(priceField).controller!.text, '500.25');
    await tester.enterText(priceField, '475');
    expect(tester.widget<TextField>(priceField).controller!.text, '475');
  }, skip: demo.isEmpty);

  test(
    'detects Colombo date boundaries and keeps the original report date',
    () {
      final observed = MarketObservation.fromMap(
        observation('2026-12-15', 100, 100),
      );
      expect(observed.isOutdated(DateTime.utc(2026, 12, 15, 18, 29)), isFalse);
      expect(observed.isOutdated(DateTime.utc(2026, 12, 15, 18, 30)), isTrue);
      expect(
        colomboDate(DateTime.utc(2026, 12, 15, 18, 30)),
        DateTime.utc(2026, 12, 16),
      );
    },
  );

  test(
    'matches controlled aliases across languages and requires the same unit',
    () {
      final tomato = catalog.match('  TOMATOES  ')!;
      expect(catalog.match('තක්කාලි'), same(tomato));
      expect(catalog.match('தக்காளி'), same(tomato));
      expect(catalog.match('tomato sauce'), isNull);
      final retail = series(tomato, kind: 'retail');
      final wholesale = series(tomato);
      final prices = [retail, wholesale, series(tomato, unit: 'gram')];
      expect(
        referencePrice(prices, tomato, ProductUnit.kg, 'Matale'),
        same(wholesale),
      );
      expect(
        referencePrice(prices, tomato, ProductUnit.piece, 'Matale'),
        isNull,
      );
    },
  );

  test('uses comparable range midpoints and omits unavailable changes', () {
    final prices = series(catalog.match('Tomato')!);
    expect(prices.change, 2000);
    expect(prices.percentage, closeTo(18.1818, .001));
    expect(prices.week.map((sample) => sample.date.day), [15, 12]);
    expect(priceChangeCents(100, 0), isNull);
    expect(priceChangePercentage(100, null), isNull);
    expect(priceChangePercentage(100, 100), 0);
  });

  testWidgets(
    'shows cached results, allows search, and opens same-series history',
    (tester) async {
      final data = MarketPrices([
        series(catalog.match('Tomato')!),
      ], cached: true);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MarketPricesScreen(loader: ({required refresh}) async => data),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Offline · Showing saved prices'), findsOneWidget);
      final search = find.byType(TextField);
      await tester.enterText(search, 'unknown');
      await tester.pumpAndSettle();
      expect(find.text('No prices match these filters.'), findsOneWidget);
      await tester.enterText(search, 'தக்காளி');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Tomato'));
      await tester.tap(find.text('Tomato'));
      await tester.pumpAndSettle();
      expect(find.text('Price History'), findsOneWidget);
      expect(find.textContaining('Previous Price ·'), findsOneWidget);
      expect(find.byType(Tooltip), findsAtLeastNWidgets(2));
    },
  );
}
