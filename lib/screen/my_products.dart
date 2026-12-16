import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/product_service.dart';
import 'product_widgets.dart';

class MyProductsScreen extends StatefulWidget {
  const MyProductsScreen({super.key});

  @override
  State<MyProductsScreen> createState() => _MyProductsScreenState();
}

class _MyProductsScreenState extends State<MyProductsScreen> {
  late final _products = ProductService.instance.watchOwn();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const green = Color(0xFF247A3D);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(
        title: Text(l10n.myProducts),
        backgroundColor: Colors.white,
        foregroundColor: green,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: green,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addProduct),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Product>>(
        stream: _products,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.productLoadFailed));
          }
          final products = snapshot.data;
          if (products == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: 1 + (products.isEmpty ? 1 : products.length),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Card(
                  color: green,
                  child: ListTile(
                    leading: const Icon(
                      Icons.inventory_2_outlined,
                      color: Colors.white,
                    ),
                    title: Text(
                      l10n.totalProducts,
                      style: const TextStyle(color: Colors.white),
                    ),
                    trailing: Text(
                      '${products.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 24),
                    ),
                  ),
                );
              }
              if (products.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.noProducts),
                );
              }
              final product = products[index - 1];
              return Card(
                child: ListTile(
                  leading: SizedBox(
                    width: 52,
                    child: ProductImage(product: product, height: 52),
                  ),
                  title: Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${product.priceText}\n${product.quantityText} · ${product.inStock ? l10n.available : l10n.unavailable}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.farmerProductDetails,
                    arguments: product.id,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
