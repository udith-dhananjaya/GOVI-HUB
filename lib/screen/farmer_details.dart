import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/product_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/farmer_welcome_banner.dart';
import '../widgets/govihub_ui.dart';
import 'product_widgets.dart';
import 'trust_widgets.dart';

class FarmerDetailsScreen extends StatefulWidget {
  const FarmerDetailsScreen({super.key, required this.farmerUid});

  final String farmerUid;

  @override
  State<FarmerDetailsScreen> createState() => _FarmerDetailsScreenState();
}

class _FarmerDetailsScreenState extends State<FarmerDetailsScreen> {
  late final _profile = UserProfileService.instance.watchFarmer(
    widget.farmerUid,
  );
  late final _products = ProductService.instance.watchAvailableByFarmer(
    widget.farmerUid,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubScaffold(
      title: l10n.farmerProfile,
      body: GoviHubScroll(
        children: [
          StreamBuilder<FarmerPublicProfile?>(
            stream: _profile,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return GoviHubNotice(l10n.profileLoadFailed);
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LinearProgressIndicator();
              }
              final profile = snapshot.data;
              if (profile == null) return GoviHubNotice(l10n.missingProfile);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  FarmerWelcomeBanner(
                    greeting: profile.name,
                    description: profile.district.isEmpty
                        ? l10n.farmer
                        : profile.district,
                  ),
                  if (profile.description.trim().isNotEmpty)
                    GoviHubCard(child: Text(profile.description)),
                ],
              );
            },
          ),
          GoviHubHeading(l10n.ratingsReviews),
          FarmerReviews(farmerUid: widget.farmerUid),
          GoviHubHeading(l10n.products),
          StreamBuilder<List<Product>>(
            stream: _products,
            builder: (context, snapshot) {
              if (snapshot.hasError) return GoviHubNotice(l10n.authFailed);
              final products = snapshot.data;
              if (products == null) return const LinearProgressIndicator();
              if (products.isEmpty) return GoviHubNotice(l10n.noProducts);
              return Column(
                spacing: 8,
                children: [
                  for (final product in products)
                    GoviHubCard(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        leading: SizedBox(
                          width: 56,
                          child: ProductImage(product: product, height: 48),
                        ),
                        title: Text(product.name),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.customerProductDetails,
                          arguments: product.id,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          ReportButton(targetType: 'user', targetId: widget.farmerUid),
        ],
      ),
    );
  }
}
