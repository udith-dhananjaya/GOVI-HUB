import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/trust_service.dart';
import '../widgets/govihub_ui.dart';
import 'trust_widgets.dart';

class RatingsReviewsScreen extends StatelessWidget {
  const RatingsReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubScaffold(
      title: l10n.ratingsReviews,
      body: GoviHubScroll(
        children: [FarmerReviews(farmerUid: TrustService.instance.currentUid)],
      ),
    );
  }
}
