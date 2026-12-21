import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:govihub/l10n/app_localizations.dart';
import 'package:govihub/routes/app_routes.dart';
import 'package:govihub/screen/add_product.dart';
import 'package:govihub/screen/customer_product_details.dart';
import 'package:govihub/screen/product_widgets.dart';
import 'package:govihub/services/product_photo.dart';
import 'package:govihub/services/product_service.dart';

const _listing = Product(
  id: 'existing-listing',
  ownerUid: 'farmer',
  name: 'Mangoes',
  category: ProductCategory.fruits,
  unit: ProductUnit.litre,
  quantityMilli: 4250,
  priceCents: 12550,
  district: 'Matara',
  location: 'Weligama',
  description: 'Picked this week ',
  available: false,
  imageUrl: 'https://example.invalid/mangoes.jpg',
);

class _ListingService implements ProductService {
  Product? saved;
  Product? original;

  @override
  String get currentUid => _listing.ownerUid;

  @override
  Stream<Product?> watchProduct(String id) =>
      Stream.value(id == _listing.id ? _listing : null);

  @override
  Future<void> save(
    Product product, {
    required Product? original,
    ProductPhoto? photo,
  }) async {
    expect(photo, isNull);
    saved = product;
    this.original = original;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Widget app(Widget home, _ListingService service) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
    onGenerateRoute: (settings) => settings.name == AppRoutes.addProduct
        ? AddProductScreen.route(settings, service: service)
        : null,
  );

  testWidgets('Farmer Edit opens the listing and saves a price-only update', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _ListingService();
    await tester.pumpWidget(
      app(
        CustomerProductDetailsScreen(
          productId: _listing.id,
          ownerView: true,
          service: service,
        ),
        service,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Product'), findsOneWidget);
    expect(
      tester.widget<AddProductScreen>(find.byType(AddProductScreen)).product,
      same(_listing),
    );
    final form = find.byType(AddProductScreen);
    final fields = find.descendant(
      of: form,
      matching: find.byType(TextFormField),
    );
    expect(
      tester
          .widgetList<TextFormField>(fields)
          .map((field) => field.controller!.text),
      ['Mangoes', 'Picked this week ', '125.5', '4.25', 'Weligama'],
    );
    expect(find.text('Fruits'), findsOneWidget);
    expect(find.text('L'), findsOneWidget);
    expect(find.text('Matara'), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
    final preview = find.descendant(
      of: form,
      matching: find.byType(ProductImage),
    );
    expect(
      tester.widget<ProductImage>(preview).product?.imageUrl,
      _listing.imageUrl,
    );

    await tester.ensureVisible(fields.at(2));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(2), '150.75');
    final update = find.widgetWithText(FilledButton, 'Update Product');
    await tester.ensureVisible(update);
    await tester.pumpAndSettle();
    await tester.tap(update);
    await tester.pumpAndSettle();

    expect(service.original, same(_listing));
    expect(service.saved?.id, _listing.id);
    expect(service.saved?.toFields(), {
      ..._listing.toFields(),
      'priceCents': 15075,
    });
    expect(find.byType(CustomerProductDetailsScreen), findsOneWidget);
  });

  testWidgets('New listings start blank and require a captured photo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = _ListingService();
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.addProduct),
              child: const Text('Open new listing'),
            ),
          ),
        ),
        service,
      ),
    );
    await tester.tap(find.text('Open new listing'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Add New Product'), findsOneWidget);
    expect(find.text('Update Product'), findsNothing);
    final fields = tester.widgetList<TextFormField>(find.byType(TextFormField));
    expect(fields.map((field) => field.controller!.text), ['', '', '', '', '']);

    for (final (index, value) in [
      'Mangoes',
      'Fresh',
      '125',
      '2',
      'Matara',
    ].indexed) {
      final field = find.byType(TextFormField).at(index);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, value);
    }
    final district = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(district);
    await tester.pumpAndSettle();
    await tester.tap(district);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ampara').last);
    await tester.pumpAndSettle();

    final save = find.widgetWithText(FilledButton, 'Add New Product');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Take a product photo before saving.'), findsOneWidget);
    expect(service.saved, isNull);
  });
}
