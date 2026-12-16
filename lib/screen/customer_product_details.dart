import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/product_service.dart';
import 'product_widgets.dart';
import 'trust_widgets.dart';

class CustomerProductDetailsScreen extends StatefulWidget {
  const CustomerProductDetailsScreen({
    super.key,
    required this.productId,
    this.ownerView = false,
    this.service,
  });

  final String productId;
  final bool ownerView;
  final ProductService? service;

  @override
  State<CustomerProductDetailsScreen> createState() =>
      _CustomerProductDetailsScreenState();
}

class _CustomerProductDetailsScreenState
    extends State<CustomerProductDetailsScreen> {
  late final _service = widget.service ?? ProductService.instance;
  late final _product = _service.watchProduct(widget.productId);
  bool _deleting = false;

  Future<void> _delete(Product product) async {
    if (_deleting) return;
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.deleteProductQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted || _deleting) return;
    setState(() => _deleting = true);
    try {
      await _service.archive(product);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.authFailed)));
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const green = Color(0xFF247A3D);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(
        title: Text(l10n.viewDetails),
        foregroundColor: green,
        backgroundColor: Colors.white,
      ),
      body: StreamBuilder<Product?>(
        stream: _product,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.productLoadFailed));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final product = snapshot.data;
          if (product == null || product.archived) {
            return Center(child: Text(l10n.productUnavailable));
          }
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              ProductImage(
                product: product,
                height: 210,
                showCaptureInfo: true,
              ),
              const SizedBox(height: 16),
              Text(
                product.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.category_outlined),
                      title: Text(categoryLabel(l10n, product.category)),
                    ),
                    ListTile(
                      leading: const Icon(Icons.currency_rupee),
                      title: Text(product.priceText),
                    ),
                    ListTile(
                      leading: const Icon(Icons.scale_outlined),
                      title: Text(product.quantityText),
                    ),
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(product.district),
                      subtitle: Text(product.location),
                    ),
                    ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(
                        product.inStock ? l10n.available : l10n.unavailable,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.description,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(product.description),
              const SizedBox(height: 18),
              if (widget.ownerView) ...[
                FilledButton.icon(
                  onPressed: _deleting
                      ? null
                      : () => Navigator.pushNamed(
                          context,
                          AppRoutes.addProduct,
                          arguments: product,
                        ),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.edit),
                ),
                OutlinedButton.icon(
                  onPressed: _deleting ? null : () => _delete(product),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.delete),
                ),
              ] else ...[
                FilledButton(
                  onPressed: product.inStock
                      ? () => Navigator.pushNamed(
                          context,
                          AppRoutes.purchaseRequest,
                          arguments: product,
                        )
                      : null,
                  child: Text(l10n.purchaseRequests),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.farmerDetails,
                    arguments: product.ownerUid,
                  ),
                  child: Text(l10n.farmerProfile),
                ),
                ReportButton(targetType: 'product', targetId: product.id),
              ],
            ],
          );
        },
      ),
    );
  }
}
