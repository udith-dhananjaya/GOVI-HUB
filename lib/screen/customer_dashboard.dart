import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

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
  ProductCategory? _category;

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
      backgroundColor: context.tone(const Color(0xFFF5F9F3), context.pageColor),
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
                        hintStyle: TextStyle(color: context.supportingColor),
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
                          icon: Icon(Icons.search, color: context.accentColor),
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
                        color: context.accentColor,
                        route: AppRoutes.browseProducts,
                        arguments: browse,
                      ),
                      DashboardQuickAction(
                        label: l10n.myRequests,
                        icon: Icons.assignment_outlined,
                        color: context.tone(
                          const Color(0xFFCE7509),
                          context.warningColor,
                        ),
                        route: AppRoutes.myRequests,
                      ),
                      DashboardQuickAction(
                        label: l10n.matchProducts,
                        icon: Icons.manage_search,
                        color: context.tone(
                          const Color(0xFF3B82F6),
                          context.infoColor,
                        ),
                        route: AppRoutes.matchProducts,
                        arguments: browse,
                      ),
                      DashboardQuickAction(
                        label: l10n.myProfile,
                        icon: Icons.person_outline_rounded,
                        color: context.tone(
                          const Color(0xFF09847C),
                          context.accentColor,
                        ),
                        route: AppRoutes.customerProfile,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FarmerSectionHeading(l10n.categories),
                  _CategoryPicker(
                    selected: _category,
                    onSelected: (category) =>
                        setState(() => _category = category),
                  ),
                  const SizedBox(height: 7),
                  _FeaturedProducts(
                    products: _products,
                    category: _category,
                    onViewAll: _browse,
                  ),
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

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({required this.selected, required this.onSelected});

  final ProductCategory? selected;
  final ValueChanged<ProductCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 7,
        children: [
          for (final category in [null, ...ProductCategory.values])
            _chip(context, l10n, category),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    AppLocalizations l10n,
    ProductCategory? category,
  ) {
    final active = category == selected;
    final (icon, color) = switch (category) {
      null => (Icons.grid_view_rounded, context.accentColor),
      ProductCategory.vegetables => (Icons.eco_outlined, context.accentColor),
      ProductCategory.fruits => (
        Icons.apple,
        context.tone(const Color(0xFFBC4732), context.dangerColor),
      ),
      ProductCategory.grains => (
        Icons.grass,
        context.tone(const Color(0xFF93620E), context.warningColor),
      ),
      ProductCategory.other => (
        Icons.category_outlined,
        context.tone(const Color(0xFF30717A), context.infoColor),
      ),
    };
    return ChoiceChip(
      selected: active,
      showCheckmark: false,
      selectedColor: context.accentColor,
      backgroundColor: context.panelColor,
      surfaceTintColor: Colors.transparent,
      side: BorderSide(
        color: active
            ? context.accentColor
            : context.tone(const Color(0xFFDAE6D8), context.borderColor),
      ),
      shape: const StadiumBorder(),
      avatar: Icon(
        icon,
        size: 17,
        color: active ? context.tone(Colors.white, context.pageColor) : color,
      ),
      label: Text(
        category == null ? l10n.allProducts : categoryLabel(l10n, category),
      ),
      labelStyle: TextStyle(
        color: active
            ? context.tone(Colors.white, context.pageColor)
            : context.headingColor,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (_) => onSelected(category),
    );
  }
}

class _FeaturedProducts extends StatelessWidget {
  const _FeaturedProducts({
    required this.products,
    required this.category,
    required this.onViewAll,
  });

  final ValueNotifier<AsyncSnapshot<List<Product>>> products;
  final ProductCategory? category;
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
                  style: TextButton.styleFrom(
                    foregroundColor: context.headingColor,
                  ),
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
        ValueListenableBuilder(
          valueListenable: products,
          builder: (context, snapshot, _) {
            if (snapshot.hasError) {
              return FarmerDashboardCard(child: Text(l10n.productLoadFailed));
            }
            final listings = snapshot.data;
            if (listings == null) {
              return FarmerDashboardCard(
                child: LinearProgressIndicator(color: context.accentColor),
              );
            }
            final featured = filterProducts(
              listings,
              search: '',
              category: category,
            ).take(4);
            if (featured.isEmpty) {
              return FarmerDashboardCard(child: Text(l10n.noProducts));
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                final largeText =
                    MediaQuery.textScalerOf(context).scale(14) > 23;
                final columns = constraints.maxWidth < (largeText ? 380 : 270)
                    ? 1
                    : 2;
                final width =
                    (constraints.maxWidth - (columns - 1) * gap) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final product in featured)
                      SizedBox(
                        key: ValueKey(product.id),
                        width: width,
                        child: _FeaturedProductCard(
                          product: product,
                          photoHeight: (width - 16) * .60,
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _FeaturedProductCard extends StatelessWidget {
  const _FeaturedProductCard({
    required this.product,
    required this.photoHeight,
  });

  final Product product;
  final double photoHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final price = NumberFormat(
      '#,##0.00',
      l10n.localeName,
    ).format(product.priceCents / 100);
    final quantity = NumberFormat(
      '#,##0.###',
      l10n.localeName,
    ).format(product.quantityMilli / 1000);
    final unit = switch (product.unit) {
      ProductUnit.kg => l10n.marketUnitKg,
      ProductUnit.gram => l10n.marketUnitGram,
      ProductUnit.litre => l10n.marketUnitLitre,
      ProductUnit.piece => l10n.marketUnitPiece,
    };
    final district = product.district.trim();
    final location = product.location.trim();
    final area = [
      if (location.isNotEmpty &&
          location.toLowerCase() != district.toLowerCase())
        location,
      if (district.isNotEmpty) district,
    ].join(', ');
    return FarmerDashboardCard(
      padding: const EdgeInsets.all(8),
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.customerProductDetails,
        arguments: product.id,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          ProductImage(product: product, height: photoHeight),
          Text(
            product.name,
            style: TextStyle(
              color: context.inkColor,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'LKR $price / $unit',
            style: TextStyle(
              color: context.headingColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '${l10n.quantity}: $quantity $unit',
            style: TextStyle(color: context.supportingColor),
          ),
          if (area.isNotEmpty)
            Row(
              spacing: 4,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.place_outlined,
                  size: 16,
                  color: context.supportingColor,
                ),
                Expanded(
                  child: Text(
                    area,
                    style: TextStyle(color: context.supportingColor),
                  ),
                ),
              ],
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: context.selectedColor,
                shape: StadiumBorder(),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Text(
                  l10n.available,
                  style: TextStyle(
                    color: context.headingColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
