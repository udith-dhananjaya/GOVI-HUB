import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/product_service.dart';
import '../services/purchase_request_service.dart';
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
    const green = Color(0xFF247A3D);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(
        title: Text(widget.matching ? l10n.matchProducts : l10n.browseProducts),
        foregroundColor: green,
        backgroundColor: Colors.white,
        actions: [
          if (!widget.matching)
            IconButton(
              tooltip: l10n.matchProducts,
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.matchProducts,
                arguments: widget.arguments == null
                    ? null
                    : BrowseProductsArguments(
                        products: widget.arguments!.products,
                      ),
              ),
              icon: const Icon(Icons.tune),
            ),
        ],
      ),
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
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(child: filters),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverList.builder(
              itemCount: results.length,
              itemBuilder: (context, index) {
                final product = results[index];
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
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          [
                            '${categoryLabel(l10n, product.category)} · ${product.district}',
                            '${product.priceText} · ${product.quantityText}',
                            if (widget.matching)
                              '${l10n.estimatedTotal} Rs. ${decimalText(estimateTotal(product.priceCents, _quantityMilli(_quantity.text)!), 2)}',
                          ].join('\n'),
                        ),
                        if (widget.matching)
                          ProductFarmerName(
                            key: ValueKey(product.ownerUid),
                            farmerUid: product.ownerUid,
                          ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.customerProductDetails,
                      arguments: product.id,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
