import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../services/product_photo.dart';
import '../services/product_service.dart';
import '../services/user_profile_service.dart';

String categoryLabel(AppLocalizations l10n, ProductCategory category) =>
    switch (category) {
      ProductCategory.vegetables => l10n.vegetables,
      ProductCategory.fruits => l10n.fruits,
      ProductCategory.grains => l10n.grains,
      ProductCategory.other => l10n.otherCategory,
    };

class ProductImage extends StatefulWidget {
  const ProductImage({
    super.key,
    this.product,
    this.preview,
    this.height = 180,
    this.cameraPlaceholder = false,
    this.showCaptureInfo = false,
  });

  final Product? product;
  final ProductPhoto? preview;
  final double height;
  final bool cameraPlaceholder;
  final bool showCaptureInfo;

  @override
  State<ProductImage> createState() => _ProductImageState();
}

class _ProductImageState extends State<ProductImage> {
  static final _cache = <(String, String, String), Future<ProductPhoto>>{};
  (String, String, String)? _key;
  Future<ProductPhoto>? _photo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ProductImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _load();
  }

  void _load() {
    final product = widget.product;
    final version = product?.imageVersion;
    if (widget.preview != null ||
        product == null ||
        version == null ||
        product.archived) {
      _key = null;
      _photo = null;
      return;
    }
    final service = ProductService.instance;
    final key = (service.currentUid, product.id, version);
    if (key == _key) return;
    _key = key;
    // Move hits to the end and bound the number of retained compressed photos.
    final cached = _cache.remove(key);
    final future = cached ?? service.loadPhoto(product);
    _cache[key] = future;
    if (_cache.length > 48) _cache.remove(_cache.keys.first);
    if (cached == null) {
      future.then<void>(
        (_) {},
        onError: (Object _, StackTrace _) {
          if (identical(_cache[key], future)) _cache.remove(key);
        },
      );
    }
    _photo = future;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.preview case final photo?) return _render(photo: photo);
    final photo = _photo;
    if (photo == null) return _render();
    return FutureBuilder<ProductPhoto>(
      key: ValueKey(_key),
      future: photo,
      builder: (_, snapshot) => _render(
        photo: snapshot.data,
        loading: snapshot.connectionState == ConnectionState.waiting,
        failed: snapshot.hasError,
      ),
    );
  }

  Widget _render({
    ProductPhoto? photo,
    bool loading = false,
    bool failed = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final height = widget.height;
    final placeholder = Center(
      child: Icon(
        failed
            ? Icons.broken_image_outlined
            : widget.cameraPlaceholder
            ? Icons.camera_alt_outlined
            : Icons.eco,
        size: height * .42,
        color: context.accentColor,
        semanticLabel: failed ? l10n.photoUnavailable : null,
      ),
    );
    final url = widget.product?.archived == true
        ? null
        : widget.product?.imageUrl;
    final surface = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: context.tone(const Color(0xFFE7F3E8), context.selectedColor),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: photo != null
              ? Image.memory(
                  photo.bytes,
                  fit: BoxFit.cover,
                  semanticLabel: l10n.photoPreview,
                  errorBuilder: (_, _, _) => placeholder,
                )
              : loading
              ? const Center(
                  child: SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : url != null && !failed
              ? Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => placeholder,
                )
              : placeholder,
        ),
      ),
    );
    if (photo == null || !widget.showCaptureInfo) return surface;
    final time = photo.capturedAt.toLocal();
    final dates = MaterialLocalizations.of(context);
    final formattedTime = dates.formatTimeOfDay(
      TimeOfDay.fromDateTime(time),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        surface,
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(Icons.camera_alt_outlined, size: 16),
            Text(l10n.cameraCaptured),
            Text(
              l10n.reportedCaptureTime(
                '${dates.formatCompactDate(time)} $formattedTime',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class LinkedProductImage extends StatefulWidget {
  const LinkedProductImage({
    super.key,
    required this.productId,
    required this.height,
    this.showCaptureInfo = false,
    this.showCategory = false,
    this.service,
  });

  final String productId;
  final double height;
  final bool showCaptureInfo;
  final bool showCategory;
  final ProductService? service;

  @override
  State<LinkedProductImage> createState() => _LinkedProductImageState();
}

class _LinkedProductImageState extends State<LinkedProductImage> {
  late final _product = (widget.service ?? ProductService.instance)
      .watchProduct(widget.productId);

  @override
  Widget build(BuildContext context) => StreamBuilder<Product?>(
    stream: _product,
    builder: (context, snapshot) {
      final product = snapshot.data;
      final photo = ProductImage(
        product: product,
        height: widget.height,
        showCaptureInfo: widget.showCaptureInfo,
      );
      if (!widget.showCategory || product == null) return photo;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          photo,
          Text(categoryLabel(AppLocalizations.of(context)!, product.category)),
        ],
      );
    },
  );
}

class ProductFarmerName extends StatefulWidget {
  const ProductFarmerName({
    super.key,
    required this.farmerUid,
    this.showDistrict = false,
    this.profiles,
  });

  final String farmerUid;
  final bool showDistrict;
  final Stream<FarmerPublicProfile?>? profiles;

  @override
  State<ProductFarmerName> createState() => _ProductFarmerNameState();
}

class _ProductFarmerNameState extends State<ProductFarmerName> {
  late final _profile =
      widget.profiles ??
      UserProfileService.instance.watchFarmer(widget.farmerUid);

  @override
  Widget build(BuildContext context) => StreamBuilder<FarmerPublicProfile?>(
    stream: _profile,
    builder: (context, snapshot) {
      final profile = snapshot.data;
      return Text(
        [
          profile?.name ?? AppLocalizations.of(context)!.farmer,
          if (widget.showDistrict &&
              profile != null &&
              profile.district.trim().isNotEmpty)
            profile.district,
        ].join(' · '),
      );
    },
  );
}
