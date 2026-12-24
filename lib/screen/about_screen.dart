import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../widgets/govihub_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const version = String.fromEnvironment(
      'FLUTTER_BUILD_NAME',
      defaultValue: '1.0.0',
    );
    final features = [
      (Icons.inventory_2_outlined, l10n.myProducts, l10n.helpListingGuide),
      (Icons.search, l10n.matchProducts, l10n.helpBrowseGuide),
      (
        Icons.store_outlined,
        l10n.directMarketplace,
        l10n.directMarketplaceDescription,
      ),
      (
        Icons.shopping_cart_outlined,
        l10n.purchaseRequests,
        l10n.purchaseRequestsDescription,
      ),
      (Icons.star_outline, l10n.ratingsReviews, l10n.ratingsReviewsDescription),
      (Icons.bar_chart, l10n.dailyMarketPrices, l10n.helpMarketGuide),
      (
        Icons.language,
        l10n.language,
        [l10n.english, l10n.sinhala, l10n.tamil].join(' · '),
      ),
    ];
    return GoviHubScaffold(
      title: l10n.aboutGoviHub,
      body: GoviHubScroll(
        children: [
          GoviHubCard(
            child: Column(
              spacing: 12,
              children: [
                const GoviHubBrand(),
                Text(l10n.appPurpose, textAlign: TextAlign.center),
                Text(
                  l10n.appVersionText(version),
                  style: TextStyle(color: context.mutedColor),
                ),
              ],
            ),
          ),
          GoviHubCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (icon, title, description) in features)
                  ListTile(
                    leading: Icon(icon, color: context.accentColor),
                    title: Text(title),
                    subtitle: Text(description),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
