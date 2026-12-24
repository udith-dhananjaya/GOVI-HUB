import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../services/product_service.dart';
import '../widgets/govihub_ui.dart';
import 'product_widgets.dart';

String marketplaceUnit(AppLocalizations l10n, ProductUnit unit) =>
    switch (unit) {
      ProductUnit.kg => l10n.marketUnitKg,
      ProductUnit.gram => l10n.marketUnitGram,
      ProductUnit.litre => l10n.marketUnitLitre,
      ProductUnit.piece => l10n.marketUnitPiece,
    };

String marketplaceMoney(AppLocalizations l10n, int cents) =>
    'LKR ${NumberFormat('#,##0.00', l10n.localeName).format(cents / 100)}';

String marketplacePrice(AppLocalizations l10n, Product product) =>
    '${marketplaceMoney(l10n, product.priceCents)} / ${marketplaceUnit(l10n, product.unit)}';

String marketplaceQuantity(AppLocalizations l10n, Product product) =>
    '${NumberFormat('#,##0.###', l10n.localeName).format(product.quantityMilli / 1000)} ${marketplaceUnit(l10n, product.unit)}';

String marketplaceLocation(Product product) => {
  if (product.location.trim().isNotEmpty) product.location.trim(),
  if (product.district.trim().isNotEmpty) product.district.trim(),
}.join(', ');

class ProductAvailabilityBadge extends StatelessWidget {
  const ProductAvailabilityBadge({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final inStock = product.inStock;
    final color = inStock
        ? context.headingColor
        : context.tone(const Color(0xFF7A4810), context.warningColor);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: inStock
              ? context.selectedColor
              : context.tone(const Color(0xFFFFF0D5), context.selectedColor),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              Icon(
                inStock ? Icons.check_circle_outline : Icons.info_outline,
                size: 16,
                color: color,
              ),
              Flexible(
                child: Text(
                  inStock
                      ? l10n.available
                      : product.available && product.quantityMilli == 0
                      ? l10n.outOfStock
                      : l10n.unavailable,
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MarketplaceProductCard extends StatelessWidget {
  const MarketplaceProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.showFarmer = false,
    this.estimatedCents,
  });

  final Product product;
  final VoidCallback onTap;
  final bool showFarmer;
  final int? estimatedCents;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final location = marketplaceLocation(product);
    return GoviHubCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            ProductImage(
              product: product,
              height: (constraints.maxWidth * .67).clamp(90.0, 228.0),
            ),
            GoviHubHeading(product.name),
            Text(
              marketplacePrice(l10n, product),
              style: TextStyle(
                color: context.headingColor,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '${l10n.quantity}: ${marketplaceQuantity(l10n, product)}',
              style: TextStyle(color: context.mutedColor, fontSize: 15),
            ),
            if (location.isNotEmpty)
              ProductDetailLine(icon: Icons.place_outlined, text: location),
            if (showFarmer)
              ProductFarmerName(
                key: ValueKey(product.ownerUid),
                farmerUid: product.ownerUid,
              ),
            if (estimatedCents case final amount?)
              Text(
                '${l10n.estimatedTotal}: ${marketplaceMoney(l10n, amount)}',
                style: TextStyle(
                  color: context.headingColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ProductAvailabilityBadge(product: product),
          ],
        ),
      ),
    );
  }
}

class ProductDetailLine extends StatelessWidget {
  const ProductDetailLine({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 7,
    children: [
      Icon(icon, size: 18, color: context.accentColor),
      Expanded(
        child: Text(
          text,
          style: TextStyle(fontSize: 16, color: context.mutedColor),
        ),
      ),
    ],
  );
}

Future<bool> confirmMarketplaceDeletion(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: context.panelColor,
          surfaceTintColor: Colors.transparent,
          title: GoviHubHeading(l10n.delete),
          content: Text(l10n.deleteProductQuestion),
          actions: [
            GoviHubButton(
              label: l10n.cancel,
              secondary: true,
              onPressed: () => Navigator.pop(context, false),
            ),
            GoviHubButton(
              label: l10n.delete,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ) ??
      false;
}
