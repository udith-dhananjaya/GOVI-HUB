import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.about),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const SizedBox(height: 20),

            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.agriculture,
                size: 75,
                color: Colors.green,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'GoviHub',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),

            Text(
              l10n.connectingFarmers,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),

            const SizedBox(height: 30),

            Text(
              l10n.aboutGoviHub,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Text(
              l10n.welcomeDescription,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),

            const SizedBox(height: 25),

            _feature(
              Icons.store,
              l10n.directMarketplace,
              l10n.directMarketplaceDescription,
            ),

            _feature(
              Icons.shopping_cart,
              l10n.purchaseRequests,
              l10n.purchaseRequestsDescription,
            ),

            _feature(
              Icons.star,
              l10n.ratingsReviews,
              l10n.ratingsReviewsDescription,
            ),

            _feature(
              Icons.inventory,
              l10n.availabilityUpdates,
              l10n.availabilityUpdatesDescription,
            ),

            const SizedBox(height: 30),

            const Text('Version 1.0.0', style: TextStyle(color: Colors.grey)),

            const SizedBox(height: 8),

            const Text('© 2026 GoviHub', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String title, String description) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.green, size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
      ),
    );
  }
}
