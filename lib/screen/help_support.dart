import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../widgets/govihub_ui.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final topics = [
      (l10n.accountSection, l10n.helpAccountGuide),
      (l10n.myProducts, l10n.helpListingGuide),
      (l10n.browseProducts, l10n.helpBrowseGuide),
      (l10n.purchaseRequests, l10n.helpRequestGuide),
      (l10n.ratingsReviews, l10n.helpTrustGuide),
      (l10n.dailyMarketPrices, l10n.helpMarketGuide),
      (l10n.settings, l10n.helpSettingsGuide),
    ];
    return GoviHubScaffold(
      title: l10n.helpSupport,
      body: GoviHubScroll(
        children: [
          GoviHubHeading(l10n.faq, large: true),
          for (final (title, answer) in topics)
            GoviHubCard(
              padding: EdgeInsets.zero,
              child: ExpansionTile(
                title: Text(title),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedAlignment: AlignmentDirectional.centerStart,
                children: [Text(answer)],
              ),
            ),
        ],
      ),
    );
  }
}
