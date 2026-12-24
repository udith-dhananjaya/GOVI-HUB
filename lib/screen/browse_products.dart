import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/product_service.dart';
import '../services/purchase_request_service.dart';
import '../widgets/govihub_ui.dart';
import 'marketplace_widgets.dart';
import 'product_widgets.dart';

class BrowseProductsArguments {
  const BrowseProductsArguments({required this.products, this.query = ''});

  final ValueListenable<AsyncSnapshot<List<Product>>> products;
  final String query;
}

class BrowseProductsScreen extends StatefulWidget {
  const BrowseProductsScreen({
    super.key,
    this.matching = false,
    this.arguments,
  });

  final bool matching;
  final BrowseProductsArguments? arguments;

  @override
  State<BrowseProductsScreen> createState() => _BrowseProductsScreenState();
}

typedef _Filters = ({
  String? district,
  ProductUnit unit,
  int? minimum,
  int? maximum,
  int? quantity,
  bool onlyAvailable,
});

class _BrowseProductsScreenState extends State<BrowseProductsScreen> {
  late final _products = ProductService.instance.watchMarketplace();
  final _form = GlobalKey<FormState>();
  late final _search = TextEditingController(text: widget.arguments?.query);
  final _minPrice = TextEditingController();
  final _maxPrice = TextEditingController();
  final _quantity = TextEditingController();
  ProductCategory? _category;
  ProductUnit _unit = ProductUnit.kg;
  String? _district;
  bool _onlyAvailable = true;
  bool _applied = false;
  bool _filtersOpen = false;
  static const _defaultFilters = (
    district: null as String?,
    unit: ProductUnit.kg,
    minimum: null as int?,
    maximum: null as int?,
    quantity: null as int?,
    onlyAvailable: true,
  );
  _Filters _active = _defaultFilters;

  @override
  void dispose() {
    for (final controller in [_search, _minPrice, _maxPrice, _quantity]) {
      controller.dispose();
    }
    super.dispose();
  }

  _Filters get _draft => (
    district: _district,
    unit: _unit,
    minimum: parseDecimal(_minPrice.text, 2),
    maximum: parseDecimal(_maxPrice.text, 2),
    quantity: _quantityMilli(_quantity.text),
    onlyAvailable: _onlyAvailable,
  );

  int? _quantityMilli(String input) {
    final number = parseDecimal(input, 3);
    return number == null || (_unit == ProductUnit.piece && number % 1000 != 0)
        ? null
        : number;
  }

  List<Product> _resultsFor(List<Product> products) {
    if (widget.matching && !_applied) return const [];
    final filters = widget.matching ? _draft : _active;
    // Browse applies the draft explicitly. Matching still uses the original same-unit comparison.
    return filterProducts(
      products,
      search: _search.text,
      category: _category,
      unit:
          widget.matching ||
              filters.quantity != null ||
              filters.minimum != null ||
              filters.maximum != null
          ? filters.unit
          : null,
      district: filters.district,
      minPrice: filters.minimum,
      maxPrice: filters.maximum,
      minQuantity: filters.quantity,
      onlyAvailable: filters.onlyAvailable,
      preferDistrict: widget.matching,
    );
  }

  void _applyFilters() {
    if (!_form.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      if (widget.matching) {
        _applied = true;
      } else {
        _active = _draft;
        _filtersOpen = false;
      }
    });
  }

  void _resetFilters() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _minPrice.clear();
      _maxPrice.clear();
      _quantity.clear();
      _category = null;
      _unit = ProductUnit.kg;
      _district = null;
      _onlyAvailable = true;
      _active = _defaultFilters;
      _applied = false;
      _filtersOpen = false;
    });
  }

  Widget _number(
    TextEditingController controller,
    String label,
    String invalid, {
    bool required = false,
    bool isQuantity = false,
  }) => TextFormField(
    controller: controller,
    decoration: goviField(
      context,
      label,
      icon: isQuantity ? Icons.scale_outlined : Icons.currency_rupee,
      required: required,
    ),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    onChanged: (_) {
      if (widget.matching) setState(() => _applied = false);
    },
    validator: (value) {
      final input = value?.trim() ?? '';
      if (!required && input.isEmpty) return null;
      final amount = isQuantity
          ? _quantityMilli(input)
          : parseDecimal(input, 2);
      final minimum = parseDecimal(_minPrice.text, 2);
      return amount == null ||
              (required && amount <= 0) ||
              (controller == _maxPrice && minimum != null && amount < minimum)
          ? invalid
          : null;
    },
  );

  List<Widget> _filterFields(AppLocalizations l10n) => [
    DropdownButtonFormField<String?>(
      initialValue: _district,
      isExpanded: true,
      decoration: goviField(
        context,
        widget.matching ? l10n.preferredDistrict : l10n.district,
        icon: Icons.place_outlined,
      ),
      items: [
        DropdownMenuItem(value: null, child: Text(l10n.chooseDistrict)),
        for (final district in sriLankanDistricts)
          DropdownMenuItem(value: district, child: Text(district)),
      ],
      onChanged: (district) => setState(() {
        _district = district;
        _applied = false;
      }),
    ),
    DropdownButtonFormField<ProductUnit>(
      initialValue: _unit,
      isExpanded: true,
      decoration: goviField(
        context,
        l10n.measurementUnit,
        icon: Icons.straighten_outlined,
      ),
      items: [
        for (final unit in ProductUnit.values)
          DropdownMenuItem(
            value: unit,
            child: Text(marketplaceUnit(l10n, unit)),
          ),
      ],
      onChanged: (unit) => setState(() {
        _unit = unit!;
        _applied = false;
      }),
    ),
    if (!widget.matching)
      _number(_minPrice, l10n.minimumUnitPrice, l10n.validPrice),
    _number(
      _maxPrice,
      l10n.maximumUnitPrice,
      l10n.validPrice,
      required: widget.matching,
    ),
    _number(
      _quantity,
      l10n.minimumQuantity,
      l10n.validQuantity,
      required: widget.matching,
      isQuantity: true,
    ),
    if (!widget.matching)
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.available),
        value: _onlyAvailable,
        onChanged: (value) => setState(() => _onlyAvailable = value),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shared = widget.arguments?.products;
    return GoviHubScaffold(
      title: widget.matching ? l10n.matchProducts : l10n.browseProducts,
      actions: [
        if (!widget.matching)
          IconButton(
            tooltip: l10n.matchProducts,
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.matchProducts,
              arguments: shared == null
                  ? null
                  : BrowseProductsArguments(products: shared),
            ),
            icon: const Icon(Icons.manage_search),
          ),
      ],
      body: shared != null
          ? ValueListenableBuilder(
              valueListenable: shared,
              builder: (context, snapshot, _) => _browse(snapshot, l10n),
            )
          : StreamBuilder<List<Product>>(
              stream: _products,
              builder: (context, snapshot) => _browse(snapshot, l10n),
            ),
    );
  }

  Widget _searchField(AppLocalizations l10n) => TextFormField(
    controller: _search,
    decoration: goviField(context, l10n.searchProducts, icon: Icons.search),
    textInputAction: TextInputAction.search,
    onChanged: (_) => setState(() => _applied = false),
    onFieldSubmitted: widget.matching ? (_) => _applyFilters() : null,
    validator: (value) => widget.matching && (value?.trim().isEmpty ?? true)
        ? l10n.fillAllFields
        : null,
  );

  Widget _browse(AsyncSnapshot<List<Product>> snapshot, AppLocalizations l10n) {
    final results = _resultsFor(snapshot.data ?? const []);
    final filtersActive = _active != _defaultFilters || _category != null;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (widget.matching)
          GoviHubCard(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 11,
                children: [
                  Text(
                    l10n.matchesHelp,
                    style: TextStyle(fontSize: 16, color: context.mutedColor),
                  ),
                  _searchField(l10n),
                  ..._filterFields(l10n),
                  GoviHubButton(
                    label: l10n.findMatches,
                    icon: Icons.manage_search,
                    onPressed: _applyFilters,
                  ),
                ],
              ),
            ),
          )
        else ...[
          GoviHubCard(
            padding: const EdgeInsets.all(8),
            child: _searchField(l10n),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 7,
              children: [
                for (final category in [null, ...ProductCategory.values])
                  ChoiceChip(
                    label: Text(
                      category == null
                          ? l10n.allProducts
                          : categoryLabel(l10n, category),
                    ),
                    selected: category == _category,
                    selectedColor: context.selectedColor,
                    backgroundColor: context.panelColor,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GoviHubButton(
              label: filtersActive
                  ? l10n.activeMarketFilters
                  : l10n.marketFilters,
              icon: Icons.tune,
              secondary: true,
              onPressed: () => setState(() => _filtersOpen = !_filtersOpen),
            ),
          ),
          if (_filtersOpen)
            GoviHubCard(
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 11,
                  children: [
                    ..._filterFields(l10n),
                    GoviHubButton(
                      label: l10n.applyMarketFilters,
                      onPressed: _applyFilters,
                    ),
                    GoviHubButton(
                      label: l10n.resetMarketFilters,
                      secondary: true,
                      onPressed: _resetFilters,
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (snapshot.hasError)
          GoviHubNotice(l10n.productLoadFailed, icon: Icons.error_outline)
        else if (!snapshot.hasData)
          Center(child: CircularProgressIndicator(color: context.accentColor))
        else if (results.isEmpty && (!widget.matching || _applied))
          GoviHubNotice(l10n.noProductMatches),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final usable = math.min(constraints.maxWidth, 900.0);
        final inset = (constraints.maxWidth - usable) / 2 + 16;
        final columns =
            usable >= 350 && MediaQuery.textScalerOf(context).scale(16) < 23
            ? 2
            : 1;
        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(inset, 12, inset, 10),
              sliver: SliverToBoxAdapter(child: header),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(inset, 0, inset, 20),
              sliver: SliverList.builder(
                itemCount: (results.length + columns - 1) ~/ columns,
                itemBuilder: (context, row) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      for (var col = 0; col < columns; col++)
                        Expanded(
                          child: row * columns + col < results.length
                              ? _productCard(results[row * columns + col])
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _productCard(Product product) => MarketplaceProductCard(
    key: ValueKey(product.id),
    product: product,
    showFarmer: widget.matching,
    estimatedCents: widget.matching
        ? estimateTotal(product.priceCents, _quantityMilli(_quantity.text)!)
        : null,
    onTap: () => Navigator.pushNamed(
      context,
      AppRoutes.customerProductDetails,
      arguments: product.id,
    ),
  );
}
