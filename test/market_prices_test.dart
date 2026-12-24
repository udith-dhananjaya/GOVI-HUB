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
import 'package:govihub/widgets/govihub_theme.dart';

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
  String market = 'Test Market',
  List<Map<String, Object>>? history,
}) => MarketSeries.fromMap({
  'market': market,
  'district': district,
  'source': 'CBSL',
  'unit': unit,
  'kind': kind,
  'history':
      history ??
      [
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
  ThemeData? theme,
}) => MaterialApp(
  theme: theme,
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

  testWidgets(
    'dark market trend badges keep their direction and text contrast',
    (tester) async {
      final tomato = catalog.products['tomato']!;
      final prices = [
        series(tomato),
        series(
          tomato,
          history: [
            observation('2026-12-15', 10000, 10000),
            observation('2026-12-12', 12000, 12000),
          ],
        ),
      ];
      await tester.pumpWidget(
        marketApp(
          Scaffold(
            body: Column(
              children: [
                for (final price in prices)
                  PriceChangeBadge(price, compact: true),
              ],
            ),
          ),
          theme: goviHubDarkTheme,
        ),
      );
      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
      expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
      for (final badge in find.byType(PriceChangeBadge).evaluate()) {
        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byWidget(badge.widget),
            matching: find.byType(DecoratedBox),
          ),
        );
        final text = tester.widget<Text>(
          find.descendant(
            of: find.byWidget(badge.widget),
            matching: find.byType(Text),
          ),
        );
        final foreground = text.style!.color!.computeLuminance();
        final background = (box.decoration as BoxDecoration).color!
            .computeLuminance();
        expect(
          (foreground + .05) / (background + .05),
          greaterThanOrEqualTo(4.5),
        );
      }
    },
  );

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
          row.product.id: (
            row.current.midpointCents,
            row.previous!.midpointCents,
            row.change,
          ),
      },
      {
        'tomato': (42500, 37500, 5000),
        'carrot': (35000, 37500, -2500),
        'cabbage': (21000, 19000, 2000),
        'beans': (41500, 47500, -6000),
      },
    );
    for (final row in prices.series) {
      expect(row.market, 'Dambulla');
      expect(row.history.map((entry) => entry.date), [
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
      expect(find.text('Rs. 425 / kg'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_upward), findsNWidgets(2));
      expect(find.byIcon(Icons.arrow_downward), findsNWidgets(2));
      await tapMarket(tester, find.text('Rs. 425 / kg'));
      expect(find.byType(MarketPriceHistoryList), findsOneWidget);
      expect(find.text('Up Rs. 50 per kg'), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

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
      await tapMarket(tester, tomatoCard);
      expect(find.text('Demo Data'), findsOneWidget);
      expect(find.text('Price History'), findsOneWidget);
      expect(find.text('Price per kg'), findsOneWidget);
      expect(find.text('Up Rs. 50 per kg'), findsOneWidget);
      expect(find.byKey(ValueKey(DateTime.utc(2026, 1, 6))), findsOneWidget);
      expect(find.byKey(ValueKey(DateTime.utc(2026, 1, 5))), findsOneWidget);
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
    expect(prices.history.map((sample) => sample.date.day), [15, 12, 5]);
    expect(priceChangeCents(100, 0), isNull);
    expect(priceChangePercentage(100, null), isNull);
    expect(priceChangePercentage(100, 100), 0);
  });

  testWidgets(
    'market and price type filters keep navigation in the same series',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 1024));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final tomato = catalog.products['tomato']!;
      final carrot = catalog.products['carrot']!;
      final data = MarketPrices([
        series(tomato),
        series(tomato, market: 'Dambulla', kind: 'retail'),
        series(tomato, market: 'Dambulla'),
        series(carrot, market: 'Dambulla', kind: 'retail', unit: 'gram'),
        series(carrot),
      ], cached: true);
      await tester.pumpWidget(
        marketApp(
          MarketPricesScreen(loader: ({required refresh}) async => data),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Showing saved prices'), findsOneWidget);
      await tapMarket(tester, find.text('All markets'));
      await tapMarket(tester, find.text('Dambulla'));
      await tapMarket(tester, find.text('Retail'));
      expect(find.byType(MarketPriceComparisonCard), findsNWidgets(2));
      final cards = tester.widgetList<MarketPriceComparisonCard>(
        find.byType(MarketPriceComparisonCard),
      );
      expect(
        cards.every(
          (card) =>
              card.series.market == 'Dambulla' &&
              card.series.kind == MarketPriceKind.retail,
        ),
        isTrue,
      );
      await tapMarket(tester, find.text('Carrot'));
      expect(find.text('Dambulla · Retail Price'), findsOneWidget);
      expect(find.text('Price per g'), findsOneWidget);
      await tapMarket(tester, find.text('Next product'));
      expect(find.text('Tomato'), findsOneWidget);
      expect(find.text('Price per kg'), findsOneWidget);
      await tapMarket(tester, find.text('Previous product'));
      expect(find.text('Carrot'), findsOneWidget);
      await tapMarket(tester, find.byType(PopupMenuButton<MarketSeries>));
      await tapMarket(tester, find.text('Tomato'));
      expect(find.text('Dambulla · Retail Price'), findsOneWidget);
      expect(find.text('Price per kg'), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<MarketPriceComparisonCard>(
              find.byType(MarketPriceComparisonCard),
            )
            .every(
              (card) =>
                  card.series.market == 'Dambulla' &&
                  card.series.kind == MarketPriceKind.retail,
            ),
        isTrue,
      );
      final search = find.byType(TextField);
      await tester.enterText(search, 'unknown');
      await tester.pumpAndSettle();
      expect(find.text('No prices match these filters.'), findsOneWidget);
      await tester.enterText(search, tomato.name('ta'));
      await tester.pumpAndSettle();
      expect(find.byType(MarketPriceComparisonCard), findsOneWidget);
    },
  );

  testWidgets(
    'renders seven available dates in order without inventing gap prices',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(450, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const dates = [
        '2026-12-15',
        '2026-12-12',
        '2026-12-11',
        '2026-12-08',
        '2026-12-05',
        '2026-12-04',
        '2026-12-01',
      ];
      final history = series(
        catalog.products['lime']!,
        history: [for (final date in dates) observation(date, 123450, 123450)],
      );
      final prices = MarketPrices([history], cached: false);
      await tester.pumpWidget(
        marketApp(
          MarketPricesScreen(loader: ({required refresh}) async => prices),
        ),
      );
      await tester.pumpAndSettle();
      final comparison = find.byType(MarketPriceComparisonCard);
      expect(
        find.descendant(
          of: comparison,
          matching: find.byIcon(Icons.eco_outlined),
        ),
        findsOneWidget,
      );
      expect(find.text('No Change'), findsOneWidget);
      expect(find.byIcon(Icons.horizontal_rule), findsOneWidget);
      await tapMarket(tester, find.text('Lime'));
      double lastTop = 0;
      for (final day in dates) {
        final row = find.byKey(ValueKey(DateTime.parse('${day}T00:00:00Z')));
        expect(row, findsOneWidget);
        final y = tester.getTopLeft(row).dy;
        expect(y, greaterThan(lastTop));
        lastTop = y;
      }
      expect(find.text('14 Dec 2026'), findsNothing);
      expect(find.text('Rs. 1,234.50'), findsNWidgets(7));
    },
  );

  testWidgets('one reported price has no previous price or direction', (
    tester,
  ) async {
    final only = series(
      catalog.products['carrot']!,
      history: [observation('2026-12-15', 3325, 3325)],
    );
    final data = MarketPrices([only], cached: false);
    await tester.pumpWidget(
      marketApp(MarketPricesScreen(loader: ({required refresh}) async => data)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Previous price unavailable'), findsOneWidget);
    expect(find.text('Rs. 33.25'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward), findsNothing);
    expect(find.byIcon(Icons.arrow_downward), findsNothing);
    await tapMarket(tester, find.text('Carrot'));
    expect(find.text('Previous price unavailable'), findsOneWidget);
    expect(find.byType(MarketPriceHistoryList), findsOneWidget);
    expect(find.text('15 Dec 2026'), findsOneWidget);
    expect(find.text('Next product'), findsNothing);
  });

  for (final language in ['en', 'si', 'ta']) {
    testWidgets(
      'comparison and history fit 320px with 200% text in $language',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 720));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final tomato = catalog.products['tomato']!;
        final record = series(tomato);
        final prices = MarketPrices([record], cached: false, isDemo: true);
        await tester.pumpWidget(
          marketApp(
            MarketPricesScreen(loader: ({required refresh}) async => prices),
            locale: Locale(language),
            scale: 2,
          ),
        );
        await tester.pumpAndSettle();
        final scroll = find.byType(Scrollable).first;
        final name = find.text(tomato.name(language));
        await tester.scrollUntilVisible(
          name.hitTestable(),
          130,
          scrollable: scroll,
        );
        await tapMarket(tester, name);
        final context = tester.element(find.byType(MarketPriceDetailsScreen));
        final l10n = AppLocalizations.of(context)!;
        expect(find.text(l10n.marketDemoData), findsOneWidget);
        final historyTitle = find.text(l10n.marketPriceHistory).hitTestable();
        await tester.scrollUntilVisible(
          historyTitle,
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(historyTitle, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
