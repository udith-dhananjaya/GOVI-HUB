import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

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

class _BrowseProductsScreenState extends State<BrowseProductsScreen> {
  late final _products = ProductService.instance.watchMarketplace();
  final _filters = GlobalKey<FormState>();
  late final _search = TextEditingController(text: widget.arguments?.query);
  final _minPrice = TextEditingController();
  final _maxPrice = TextEditingController();
  final _quantity = TextEditingController();
  ProductCategory? _category;
  ProductUnit _unit = ProductUnit.kg;
  String? _district;
  bool _onlyAvailable = true;
  bool _applied = false;

  @override
  void dispose() {
    for (final controller in [_search, _minPrice, _maxPrice, _quantity]) {
      controller.dispose();
    }
    super.dispose();
  }

  List<Product> _matchingProducts(List<Product> products) {
    if (widget.matching && !_applied) return const [];
    final minPrice = parseDecimal(_minPrice.text, 2);
    final maxPrice = parseDecimal(_maxPrice.text, 2);
    final quantity = _quantityMilli(_quantity.text);
    return filterProducts(
      products,
      search: _search.text,
      category: _category,
      unit:
          widget.matching ||
              quantity != null ||
              minPrice != null ||
              maxPrice != null
          ? _unit
          : null,
      district: _district,
      minPrice: minPrice,
      maxPrice: maxPrice,
      minQuantity: quantity,
      onlyAvailable: _onlyAvailable,
      preferDistrict: widget.matching,
    );
  }

  int? _quantityMilli(String input) {
    final number = parseDecimal(input, 3);
    return number == null || (_unit == ProductUnit.piece && number % 1000 != 0)
        ? null
        : number;
  }

  void _changed() => setState(() => _applied = false);

  Widget _number(
    TextEditingController controller,
    String label,
    String invalid, {
    bool required = false,
    bool isQuantity = false,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) {
        _changed();
        if (!widget.matching) _filters.currentState?.validate();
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
  }

  Widget _filterFields(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!widget.matching)
        DropdownButtonFormField<ProductCategory?>(
          initialValue: _category,
          decoration: InputDecoration(labelText: l10n.category),
          items: [
            DropdownMenuItem(value: null, child: Text(l10n.category)),
            for (final category in ProductCategory.values)
              DropdownMenuItem(
                value: category,
                child: Text(categoryLabel(l10n, category)),
              ),
          ],
          onChanged: (category) => setState(() => _category = category),
        ),
      DropdownButtonFormField<String?>(
        initialValue: _district,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: widget.matching ? l10n.preferredDistrict : l10n.district,
        ),
        items: [
          DropdownMenuItem(value: null, child: Text(l10n.district)),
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
        decoration: InputDecoration(labelText: l10n.measurementUnit),
        items: [
          for (final unit in ProductUnit.values)
            DropdownMenuItem(value: unit, child: Text(unit.name)),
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
    ],
  );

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
      body: widget.arguments != null
          ? ValueListenableBuilder(
              valueListenable: widget.arguments!.products,
              builder: (context, snapshot, _) =>
                  _results(context, snapshot, l10n),
            )
          : StreamBuilder<List<Product>>(
              stream: _products,
              builder: (context, snapshot) => _results(context, snapshot, l10n),
            ),
    );
  }

  Widget _results(
    BuildContext context,
    AsyncSnapshot<List<Product>> snapshot,
    AppLocalizations l10n,
  ) {
    final results = _matchingProducts(snapshot.data ?? const []);
    final filters = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _search,
          decoration: InputDecoration(
            labelText: l10n.searchProducts,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (_) => _changed(),
          validator: (value) =>
              widget.matching && (value?.trim().isEmpty ?? true)
              ? l10n.fillAllFields
              : null,
        ),
        if (widget.matching) ...[
          _filterFields(l10n),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              if (_filters.currentState!.validate()) {
                setState(() => _applied = true);
              }
            },
            child: Text(l10n.matchProducts),
          ),
        ] else
          ExpansionTile(
            title: Text(l10n.category),
            tilePadding: EdgeInsets.zero,
            maintainState: true,
            children: [_filterFields(l10n)],
          ),
        const SizedBox(height: 16),
        if (snapshot.hasError)
          Text(l10n.productLoadFailed)
        else if (!snapshot.hasData)
          const Center(child: CircularProgressIndicator())
        else if (results.isEmpty && (!widget.matching || _applied))
          Text(l10n.noProducts),
      ],
    );
    return Form(
      key: _filters,
      child: LayoutBuilder(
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
                sliver: SliverToBoxAdapter(child: filters),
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
      ),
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
