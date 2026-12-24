import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../widgets/govihub_ui.dart';
import '../routes/app_routes.dart';
import '../services/product_service.dart';
import 'marketplace_widgets.dart';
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
    final confirm = await confirmMarketplaceDeletion(context);
    if (!confirm || !mounted || _deleting) return;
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
    return StreamBuilder<Product?>(
      stream: _product,
      builder: (context, snapshot) {
        final product = snapshot.data;
        final visible =
            product != null && !product.archived && !snapshot.hasError;
        return GoviHubScaffold(
          title: l10n.viewDetails,
          bottom: !widget.ownerView && visible
              ? ColoredBox(
                  color: context.panelColor,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                      child: GoviHubButton(
                        label: product.inStock
                            ? l10n.purchaseRequests
                            : l10n.productUnavailable,
                        icon: Icons.shopping_basket_outlined,
                        onPressed: product.inStock
                            ? () => Navigator.pushNamed(
                                context,
                                AppRoutes.purchaseRequest,
                                arguments: product,
                              )
                            : null,
                      ),
                    ),
                  ),
                )
              : null,
          body: snapshot.hasError
              ? GoviHubScroll(
                  center: true,
                  children: [
                    GoviHubNotice(
                      l10n.productLoadFailed,
                      icon: Icons.error_outline,
                    ),
                  ],
                )
              : snapshot.connectionState == ConnectionState.waiting
              ? Center(
                  child: CircularProgressIndicator(color: context.accentColor),
                )
              : !visible
              ? GoviHubScroll(
                  center: true,
                  children: [GoviHubNotice(l10n.productUnavailable)],
                )
              : _details(context, l10n, product),
        );
      },
    );
  }

  Widget _details(
    BuildContext context,
    AppLocalizations l10n,
    Product product,
  ) {
    final location = marketplaceLocation(product);
    return GoviHubScroll(
      children: [
        GoviHubCard(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 9,
            children: [
              ProductImage(
                product: product,
                height: 224,
                showCaptureInfo: true,
              ),
              GoviHubHeading(product.name, large: true),
              Text(
                marketplacePrice(l10n, product),
                style: TextStyle(
                  color: context.headingColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 25,
                ),
              ),
              ProductAvailabilityBadge(product: product),
            ],
          ),
        ),
        GoviHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 9,
            children: [
              GoviHubHeading(l10n.marketProductInfo),
              ProductDetailLine(
                icon: Icons.category_outlined,
                text: categoryLabel(l10n, product.category),
              ),
              ProductDetailLine(
                icon: Icons.scale_outlined,
                text: '${l10n.quantity}: ${marketplaceQuantity(l10n, product)}',
              ),
              if (location.isNotEmpty)
                ProductDetailLine(icon: Icons.place_outlined, text: location),
              if (product.description.trim().isNotEmpty) ...[
                const Divider(),
                GoviHubHeading(l10n.description),
                Text(
                  product.description,
                  style: TextStyle(
                    fontSize: 16,
                    color: context.mutedColor,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (widget.ownerView) ...[
          GoviHubButton(
            label: l10n.edit,
            icon: Icons.edit_outlined,
            onPressed: _deleting
                ? null
                : () => Navigator.pushNamed(
                    context,
                    AppRoutes.addProduct,
                    arguments: product,
                  ),
          ),
          GoviHubButton(
            label: l10n.delete,
            icon: Icons.delete_outline,
            secondary: true,
            busy: _deleting,
            onPressed: () => _delete(product),
          ),
        ] else ...[
          GoviHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 7,
              children: [
                GoviHubHeading(l10n.farmerDetails),
                GoviHubButton(
                  label: l10n.farmerProfile,
                  secondary: true,
                  icon: Icons.person_outline,
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.farmerDetails,
                    arguments: product.ownerUid,
                  ),
                ),
                ExpansionTile(
                  key: ValueKey(product.ownerUid),
                  tilePadding: EdgeInsets.zero,
                  title: Text(l10n.ratingsReviews),
                  children: [
                    ProductFarmerName(farmerUid: product.ownerUid),
                    FarmerReviews(
                      farmerUid: product.ownerUid,
                      showEntries: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
          ReportButton(targetType: 'product', targetId: product.id),
        ],
      ],
    );
  }
}
