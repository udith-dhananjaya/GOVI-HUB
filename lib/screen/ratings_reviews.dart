import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/trust_service.dart';
import 'trust_widgets.dart';

class RatingsReviewsScreen extends StatelessWidget {
  const RatingsReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(title: Text(l10n.ratingsReviews)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [FarmerReviews(farmerUid: TrustService.instance.currentUid)],
      ),
    );
  }
}
