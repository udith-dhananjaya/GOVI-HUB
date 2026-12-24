import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../services/product_photo.dart';
import '../services/product_service.dart';
import 'product_camera.dart';
import 'market_prices_screen.dart';
import 'product_widgets.dart';
import 'marketplace_widgets.dart';
import '../widgets/govihub_ui.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key, this.product, this.service});

  final Product? product;
  final ProductService? service;

  static Route<void> route(RouteSettings settings, {ProductService? service}) {
    final product = settings.arguments as Product?;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => AddProductScreen(product: product, service: service),
    );
  }

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _quantity = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  late final _service = widget.service ?? ProductService.instance;
  late final String _id = widget.product?.id ?? _service.newId();
  ProductCategory _category = ProductCategory.vegetables;
  ProductUnit _unit = ProductUnit.kg;
  String? _district;
  bool _available = true;
  bool _busy = false;
  ProductPhoto? _photo;
  String? _photoVersion;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product == null) return;
    _name.text = product.name;
    _price.text = decimalText(product.priceCents, 2);
    _quantity.text = decimalText(product.quantityMilli, 3);
    _description.text = product.description;
    _location.text = product.location;
    _category = product.category;
    _unit = product.unit;
    _district = product.district;
    _available = product.available;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _price,
      _quantity,
      _description,
      _location,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final original = widget.product;
    if (original == null && _photo == null) {
      _showError(l10n.photoRequired);
      return;
    }
    setState(() => _busy = true);
    try {
      await _service.save(
        Product(
          id: _id,
          ownerUid: _service.currentUid,
          name: _editedText(_name, original?.name),
          category: _category,
          unit: _unit,
          quantityMilli: parseDecimal(_quantity.text, 3)!,
          priceCents: parseDecimal(_price.text, 2)!,
          district: _district!,
          location: _editedText(_location, original?.location),
          description: _editedText(_description, original?.description),
          available: _available,
          imageUrl: _photo == null ? original?.imageUrl : null,
          imageVersion: _photoVersion ?? original?.imageVersion,
        ),
        original: original,
        photo: _photo,
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.productSaved)));
        Navigator.pop(context);
      }
    } catch (error) {
      if (!mounted) return;
      _showError(
        error is StateError
            ? l10n.quantityChanged
            : _photo != null
            ? l10n.photoUploadFailed
            : l10n.authFailed,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _takePhoto() async {
    final photo = await Navigator.push<ProductPhoto>(
      context,
      MaterialPageRoute(builder: (_) => const ProductCameraScreen()),
    );
    if (!mounted || photo == null) return;
    setState(() {
      _photo = photo;
      _photoVersion = _service.newId();
    });
  }

  String _editedText(TextEditingController controller, String? original) =>
      controller.text == original ? controller.text : controller.text.trim();

  Widget _textField(
    TextEditingController controller,
    String title,
    IconData icon, {
    int? decimals,
    String? invalid,
    int maxLines = 1,
    int maxLength = 120,
    bool zeroAllowed = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return TextFormField(
      controller: controller,
      enabled: !_busy,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: decimals == null
          ? null
          : const TextInputType.numberWithOptions(decimal: true),
      decoration: _decoration(title, icon).copyWith(counterText: ''),
      validator: (value) {
        if (decimals == null) {
          return value == null || value.trim().isEmpty
              ? l10n.fillAllFields
              : null;
        }
        final number = parseDecimal(value ?? '', decimals);
        return number == null || (!zeroAllowed && number == 0) ? invalid : null;
      },
    );
  }

  InputDecoration _decoration(String title, IconData icon) =>
      goviField(context, title, icon: icon);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = widget.product != null;
    final existingDistrict = widget.product?.district;
    final districts = [
      ...sriLankanDistricts,
      if (existingDistrict != null &&
          !sriLankanDistricts.contains(existingDistrict))
        existingDistrict,
    ];
    final canRetake =
        _photo != null ||
        widget.product?.imageVersion != null ||
        widget.product?.imageUrl != null;
    return PopScope(
      canPop: !_busy,
      child: GoviHubScaffold(
        title: editing ? l10n.editProduct : l10n.addProduct,
        body: Form(
          key: _form,
          child: GoviHubScroll(
            children: [
              _section(l10n.photoPreview, [
                ProductImage(
                  product: widget.product,
                  preview: _photo,
                  cameraPlaceholder: true,
                  showCaptureInfo: true,
                  height: 188,
                ),
                Text(
                  l10n.productPhotoInstructions,
                  style: TextStyle(fontSize: 15, color: context.mutedColor),
                ),
                GoviHubButton(
                  label: canRetake ? l10n.retakePhoto : l10n.takeProductPhoto,
                  onPressed: _busy ? null : _takePhoto,
                  icon: Icons.camera_alt_outlined,
                  secondary: true,
                ),
              ]),
              _section(l10n.marketProductInfo, [
                _textField(_name, l10n.productName, Icons.eco_outlined),
                DropdownButtonFormField<ProductCategory>(
                  initialValue: _category,
                  isExpanded: true,
                  decoration: _decoration(
                    l10n.category,
                    Icons.category_outlined,
                  ),
                  items: [
                    for (final category in ProductCategory.values)
                      DropdownMenuItem(
                        value: category,
                        child: Text(categoryLabel(l10n, category)),
                      ),
                  ],
                  onChanged: _busy ? null : (value) => _category = value!,
                ),
                _textField(
                  _description,
                  l10n.description,
                  Icons.description_outlined,
                  maxLines: 4,
                  maxLength: 1000,
                ),
              ]),
              _section(l10n.marketPriceQuantity, [
                CardTheme(
                  data: CardThemeData(
                    color: context.selectedColor,
                    elevation: 0,
                    surfaceTintColor: Colors.transparent,
                  ),
                  child: ProductMarketReference(
                    name: _name,
                    unit: _unit,
                    district: _district,
                  ),
                ),
                _textField(
                  _price,
                  '${l10n.marketSellingPrice} (LKR)',
                  Icons.currency_rupee,
                  decimals: 2,
                  invalid: l10n.validPrice,
                ),
                DropdownButtonFormField<ProductUnit>(
                  initialValue: _unit,
                  isExpanded: true,
                  decoration: _decoration(
                    l10n.measurementUnit,
                    Icons.scale_outlined,
                  ),
                  items: [
                    for (final unit in ProductUnit.values)
                      DropdownMenuItem(
                        value: unit,
                        child: Text(marketplaceUnit(l10n, unit)),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _unit = value!),
                ),
                _textField(
                  _quantity,
                  l10n.quantity,
                  Icons.scale_outlined,
                  decimals: _unit == ProductUnit.piece ? 0 : 3,
                  invalid: l10n.validQuantity,
                  zeroAllowed: true,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.availability),
                  value: _available,
                  activeThumbColor: context.accentColor,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _available = value),
                ),
              ]),
              _section(l10n.location, [
                DropdownButtonFormField<String>(
                  initialValue: _district,
                  isExpanded: true,
                  decoration: _decoration(
                    l10n.district,
                    Icons.location_city_outlined,
                  ),
                  items: [
                    for (final district in districts)
                      DropdownMenuItem(value: district, child: Text(district)),
                  ],
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _district = value),
                  validator: (value) =>
                      value == null ? l10n.fillAllFields : null,
                ),
                _textField(
                  _location,
                  l10n.location,
                  Icons.location_on_outlined,
                ),
              ]),
              GoviHubButton(
                label: editing ? l10n.updateProduct : l10n.addProduct,
                icon: Icons.check,
                busy: _busy,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> fields) => GoviHubCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [GoviHubHeading(title), ...fields],
    ),
  );
}
