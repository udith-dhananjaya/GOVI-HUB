import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/l10n/app_localizations.dart';
import 'package:govihub/l10n/app_localizations_en.dart';
import 'package:govihub/screen/browse_products.dart';
import 'package:govihub/screen/customer_product_details.dart';
import 'package:govihub/screen/marketplace_widgets.dart';
import 'package:govihub/screen/my_products.dart';
import 'package:govihub/screen/product_widgets.dart';
import 'package:govihub/screen/purchase_request.dart';
import 'package:govihub/services/product_service.dart';
import 'package:material_ui/material_ui.dart';

Product listing(
  String name,
  ProductCategory category, {
  bool available = true,
}) => Product(
  id: name,
  ownerUid: 'test-farmer',
  name: name,
  category: category,
  unit: ProductUnit.kg,
  quantityMilli: 5000,
  priceCents: 42500,
  district: 'Matale',
  location: 'Dambulla',
  description: 'Fresh from the farm',
  available: available,
);

class _Listings implements ProductService {
  _Listings(this.product);
  final Product product;
  final archived = <Product>[];

  @override
  Stream<Product?> watchProduct(String id) => Stream.value(product);

  @override
  Stream<List<Product>> watchOwn() => Stream.value([product]);

  @override
  Future<void> archive(Product product) async => archived.add(product);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget app(Widget home, {String language = 'en', double scale = 1}) =>
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    );

Future<void> press(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  final en = AppLocalizationsEn();
  final tomato = listing('Tomato', ProductCategory.vegetables);
  final mango = listing('Mango', ProductCategory.fruits);
  final sold = listing('Banana', ProductCategory.fruits, available: false);

  testWidgets(
    'browse applies and resets availability filters and category chips',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(450, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final products = ValueNotifier(
        AsyncSnapshot.withData(ConnectionState.active, [tomato, mango, sold]),
      );
      addTearDown(products.dispose);
      await tester.pumpWidget(
        app(
          BrowseProductsScreen(
            arguments: BrowseProductsArguments(products: products),
          ),
        ),
      );
      final cards = find.byType(MarketplaceProductCard);
      expect(cards, findsNWidgets(2));
      await press(tester, find.widgetWithText(ChoiceChip, en.fruits));
      expect(
        find.widgetWithText(MarketplaceProductCard, 'Mango'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(MarketplaceProductCard, 'Tomato'),
        findsNothing,
      );
      await press(tester, find.text(en.activeMarketFilters));
      await press(tester, find.byType(SwitchListTile));
      await press(tester, find.text(en.applyMarketFilters));
      expect(
        find.widgetWithText(MarketplaceProductCard, 'Banana'),
        findsOneWidget,
      );
      await press(tester, find.text(en.activeMarketFilters));
      await press(tester, find.text(en.resetMarketFilters));
      expect(cards, findsNWidgets(2));
      await tester.enterText(find.byType(TextFormField), 'unknown crop');
      await tester.pumpAndSettle();
      expect(find.text(en.noProductMatches), findsOneWidget);
    },
  );

  for (final language in ['en', 'si', 'ta']) {
    testWidgets('browse fits 320px at 200 percent in $language', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final products = ValueNotifier(
        AsyncSnapshot.withData(ConnectionState.active, [tomato]),
      );
      addTearDown(products.dispose);
      await tester.pumpWidget(
        app(
          BrowseProductsScreen(
            arguments: BrowseProductsArguments(products: products),
          ),
          language: language,
          scale: 2,
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Tomato'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(ProductImage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'unavailable product details disable purchase and show the photo fallback',
    (tester) async {
      await tester.pumpWidget(
        app(
          CustomerProductDetailsScreen(
            productId: sold.id,
            service: _Listings(sold),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsOneWidget);
      expect(find.byType(ProductImage), findsOneWidget);
      expect(find.text(en.unavailable), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, en.productUnavailable),
      );
      expect(button.onPressed, isNull);
    },
  );

  testWidgets(
    'request rejects quantities above stock and displays an estimate for valid amounts',
    (tester) async {
      await tester.pumpWidget(app(PurchaseRequestScreen(product: tomato)));
      final quantity = find.byType(TextFormField).first;
      await tester.ensureVisible(quantity);
      await tester.pumpAndSettle();
      await tester.enterText(quantity, '6');
      await press(tester, find.text(en.sendRequest));
      expect(find.text(en.validQuantity), findsOneWidget);
      await tester.enterText(quantity, '2');
      await tester.pumpAndSettle();
      expect(find.textContaining('LKR 850.00'), findsOneWidget);
    },
  );

  testWidgets('My Products asks before archiving a listing', (tester) async {
    final service = _Listings(tomato);
    await tester.pumpWidget(app(MyProductsScreen(service: service)));
    await tester.pumpAndSettle();
    await press(tester, find.widgetWithText(OutlinedButton, en.delete));
    expect(find.text(en.deleteProductQuestion), findsOneWidget);
    await press(tester, find.widgetWithText(OutlinedButton, en.cancel));
    expect(service.archived, isEmpty);
  });
}
