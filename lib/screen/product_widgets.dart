import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/product_service.dart';
import '../services/user_profile_service.dart';

String categoryLabel(AppLocalizations l10n, ProductCategory category) =>
    switch (category) {
      ProductCategory.vegetables => l10n.vegetables,
      ProductCategory.fruits => l10n.fruits,
      ProductCategory.grains => l10n.grains,
      ProductCategory.other => l10n.otherCategory,
    };

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.height = 180});

  final String? url;
  final double height;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: const Color(0xFFE7F3E8),
      child: Center(
        child: Icon(
          Icons.eco,
          size: height / 2,
          color: const Color(0xFF247A3D),
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: url == null
            ? placeholder
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

class ProductFarmerName extends StatefulWidget {
  const ProductFarmerName({super.key, required this.farmerUid});

  final String farmerUid;

  @override
  State<ProductFarmerName> createState() => _ProductFarmerNameState();
}

class _ProductFarmerNameState extends State<ProductFarmerName> {
  late final _profile = UserProfileService.instance.watchFarmer(
    widget.farmerUid,
  );

  @override
  Widget build(BuildContext context) => StreamBuilder<FarmerPublicProfile?>(
    stream: _profile,
    builder: (context, snapshot) =>
        Text(snapshot.data?.name ?? AppLocalizations.of(context)!.farmer),
  );
}
