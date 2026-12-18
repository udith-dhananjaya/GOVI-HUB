import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/product_service.dart';
import '../widgets/app_background.dart';
import '../widgets/customer_welcome_banner.dart';
import '../widgets/dashboard_chrome.dart';
import '../widgets/farmer_dashboard_card.dart';
import 'browse_products.dart';
import 'product_widgets.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key, this.customerName, this.products});

  final String? customerName;
  final Stream<List<Product>>? products;

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  final _search = TextEditingController();
  final _products = ValueNotifier(const AsyncSnapshot<List<Product>>.waiting());
  late final StreamSubscription<List<Product>> _subscription;

  @override
  void initState() {
    super.initState();
    // The preview and browsing routes share one live marketplace subscription.
    final stream =
        widget.products ?? ProductService.instance.watchMarketplace();
    _subscription = stream.listen(
      (products) => _products.value = AsyncSnapshot.withData(
        ConnectionState.active,
        products,
      ),
      onError: (Object error, StackTrace stack) => _products.value =
          AsyncSnapshot.withError(ConnectionState.active, error, stack),
    );
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    _products.dispose();
    _search.dispose();
    super.dispose();
  }

  void _browse([String query = '']) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.pushNamed(
      context,
      AppRoutes.browseProducts,
      arguments: BrowseProductsArguments(
        products: _products,
        query: query.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = widget.customerName?.trim() ?? '';
    final browse = BrowseProductsArguments(products: _products);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F3),
      appBar: dashboardHeader(
        context,
        subtitle: l10n.customerDashboard,
        notificationsRoute: AppRoutes.customerNotifications,
      ),
      body: AppBackground(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 5, 16, 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomerWelcomeBanner(
                    greeting: name.isEmpty
                        ? l10n.customerWelcome
                        : l10n.customerWelcomeNamed(name),
                    description: l10n.customerDashboardDescription,
                  ),
                  const SizedBox(height: 10),
                  FarmerDashboardCard(
                    padding: EdgeInsets.zero,
                    child: TextField(
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _browse,
                      decoration: InputDecoration(
                        hintText: l10n.customerSearchHint,
                        hintStyle: const TextStyle(color: farmerSecondaryText),
                        contentPadding: const EdgeInsetsDirectional.fromSTEB(
                          14,
                          10,
                          0,
                          10,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        suffixIcon: IconButton(
                          tooltip: l10n.search,
                          onPressed: () => _browse(_search.text),
                          icon: const Icon(Icons.search, color: farmerGreen),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FarmerSectionHeading(l10n.quickActions),
                  const SizedBox(height: 8),
                  DashboardQuickActions(
                    actions: [
                      DashboardQuickAction(
                        label: l10n.browseProducts,
                        icon: Icons.shopping_basket_outlined,
                        color: farmerGreen,
                        route: AppRoutes.browseProducts,
                        arguments: browse,
                      ),
                      DashboardQuickAction(
                        label: l10n.myRequests,
                        icon: Icons.assignment_outlined,
                        color: const Color(0xFFCE7509),
                        route: AppRoutes.myRequests,
                      ),
                      DashboardQuickAction(
                        label: l10n.matchProducts,
                        icon: Icons.manage_search,
                        color: const Color(0xFF3B82F6),
                        route: AppRoutes.matchProducts,
                        arguments: browse,
                      ),
                      DashboardQuickAction(
                        label: l10n.myProfile,
                        icon: Icons.person_outline_rounded,
                        color: const Color(0xFF09847C),
                        route: AppRoutes.customerProfile,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _FeaturedProducts(products: _products, onViewAll: _browse),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: DashboardNavigation(
        productsRoute: AppRoutes.browseProducts,
        requestsRoute: AppRoutes.myRequests,
        profileRoute: AppRoutes.customerProfile,
        productsArguments: browse,
      ),
    );
  }
}

class _FeaturedProducts extends StatelessWidget {
  const _FeaturedProducts({required this.products, required this.onViewAll});

  final ValueNotifier<AsyncSnapshot<List<Product>>> products;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: FarmerSectionHeading(l10n.featuredProducts)),
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: onViewAll,
                  style: TextButton.styleFrom(foregroundColor: farmerDarkGreen),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(l10n.viewAll, textAlign: TextAlign.end),
                      ),
                      const Icon(Icons.chevron_right, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        ValueListenableBuilder<AsyncSnapshot<List<Product>>>(
          valueListenable: products,
          builder: (context, snapshot, _) {
            if (snapshot.hasError) return Text(l10n.productLoadFailed);
            final products = snapshot.data;
            if (products == null) return const LinearProgressIndicator();
            final featured = products
                .where((product) => product.inStock)
                .take(3)
                .toList();
            return Column(
              children: [
                if (featured.isEmpty) Text(l10n.noProducts),
                for (final product in featured)
                  Card(
                    child: ListTile(
                      leading: SizedBox(
                        width: 52,
                        child: ProductImage(product: product, height: 52),
                      ),
                      title: Text(product.name),
                      subtitle: Text(
                        '${product.priceText} · ${product.district}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.customerProductDetails,
                        arguments: product.id,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
