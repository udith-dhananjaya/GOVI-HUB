import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/product_service.dart';
import '../widgets/govihub_ui.dart';
import 'marketplace_widgets.dart';
import 'product_widgets.dart';

class MyProductsScreen extends StatefulWidget {
  const MyProductsScreen({super.key, this.service});

  final ProductService? service;

  @override
  State<MyProductsScreen> createState() => _MyProductsScreenState();
}

class _MyProductsScreenState extends State<MyProductsScreen> {
  late final _service = widget.service ?? ProductService.instance;
  late final _products = _service.watchOwn();
  String _query = '';
  bool? _inStock;
  String? _deleting;

  Future<void> _delete(Product product) async {
    if (_deleting != null) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmMarketplaceDeletion(context);
    if (!confirmed || !mounted || _deleting != null) return;
    setState(() => _deleting = product.id);
    try {
      await _service.archive(product);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.authFailed)));
      }
    } finally {
      if (mounted) setState(() => _deleting = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubScaffold(
      title: l10n.myProducts,
      body: StreamBuilder<List<Product>>(
        stream: _products,
        builder: (context, snapshot) {
          final all = snapshot.data ?? const <Product>[];
          final products = all
              .where(
                (product) =>
                    (_inStock == null || product.inStock == _inStock) &&
                    product.name.toLowerCase().contains(_query),
              )
              .toList();
          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 9,
                    children: [
                      GoviHubButton(
                        label: l10n.addProduct,
                        icon: Icons.add,
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.addProduct),
                      ),
                      if (snapshot.hasError)
                        GoviHubNotice(
                          l10n.productLoadFailed,
                          icon: Icons.error_outline,
                        )
                      else if (!snapshot.hasData)
                        Center(
                          child: CircularProgressIndicator(
                            color: context.accentColor,
                          ),
                        )
                      else ...[
                        GoviHubCard(
                          padding: const EdgeInsets.all(8),
                          child: TextField(
                            decoration: goviField(
                              context,
                              l10n.searchProducts,
                              icon: Icons.search,
                            ),
                            onChanged: (value) => setState(
                              () => _query = value.trim().toLowerCase(),
                            ),
                          ),
                        ),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            spacing: 7,
                            children: [
                              for (final (filter, label) in <(bool?, String)>[
                                (null, l10n.allProducts),
                                (true, l10n.available),
                                (false, l10n.unavailable),
                              ])
                                ChoiceChip(
                                  label: Text(label),
                                  selected: _inStock == filter,
                                  selectedColor: context.selectedColor,
                                  backgroundColor: context.panelColor,
                                  onSelected: (_) =>
                                      setState(() => _inStock = filter),
                                ),
                            ],
                          ),
                        ),
                        if (products.isEmpty)
                          GoviHubNotice(
                            all.isEmpty
                                ? l10n.noProducts
                                : l10n.noProductMatches,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                sliver: SliverList.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) =>
                      _listing(l10n, products[index]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _listing(AppLocalizations l10n, Product product) => Padding(
    key: ValueKey(product.id),
    padding: const EdgeInsets.only(bottom: 10),
    child: GoviHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.farmerProductDetails,
              arguments: product.id,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                SizedBox(
                  width: 76,
                  child: ProductImage(product: product, height: 76),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      GoviHubHeading(product.name),
                      Text(
                        marketplacePrice(l10n, product),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                          color: context.headingColor,
                        ),
                      ),
                      Text(
                        '${l10n.quantity}: ${marketplaceQuantity(l10n, product)}',
                        style: TextStyle(
                          color: context.mutedColor,
                          fontSize: 15,
                        ),
                      ),
                      ProductAvailabilityBadge(product: product),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.accentColor),
              ],
            ),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 4,
            children: [
              GoviHubButton(
                label: l10n.edit,
                icon: Icons.edit_outlined,
                secondary: true,
                onPressed: _deleting == null
                    ? () => Navigator.pushNamed(
                        context,
                        AppRoutes.addProduct,
                        arguments: product,
                      )
                    : null,
              ),
              GoviHubButton(
                label: l10n.delete,
                icon: Icons.delete_outline,
                secondary: true,
                busy: _deleting == product.id,
                onPressed: _deleting == null ? () => _delete(product) : null,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
