import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/purchase_request_service.dart';
import '../widgets/app_background.dart';
import '../widgets/farmer_dashboard_card.dart';
import '../widgets/farmer_welcome_banner.dart';
import 'market_prices_screen.dart';
import 'product_widgets.dart';
import 'request_widgets.dart';

class FarmerDashboard extends StatefulWidget {
  const FarmerDashboard({super.key, this.farmerName});

  final String? farmerName;

  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  late final _requests = PurchaseRequestService.instance
      .watchMine(farmer: true)
      .asBroadcastStream(onCancel: (subscription) => subscription.cancel());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final farmerName = widget.farmerName?.trim() ?? '';
    final textScaler = MediaQuery.textScalerOf(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7FAF1),
        surfaceTintColor: Colors.transparent,
        foregroundColor: farmerDarkGreen,
        scrolledUnderElevation: 0,
        toolbarHeight: math.max(64, textScaler.scale(44) + 14),
        titleSpacing: 16,
        title: Row(
          children: [
            const GoviHubLeafMark(),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.appTitle,
                    textScaler: textScaler.clamp(maxScaleFactor: 1.4),
                    style: const TextStyle(
                      color: farmerDarkGreen,
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      height: 1.05,
                    ),
                  ),
                  Text(
                    l10n.farmerDashboard,
                    textScaler: textScaler.clamp(maxScaleFactor: 1.6),
                    style: const TextStyle(
                      color: farmerDarkGreen,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.notifications,
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.farmerNotifications),
          ),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AppBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FarmerWelcomeBanner(
                greeting: farmerName.isEmpty
                    ? l10n.farmerWelcome
                    : l10n.farmerWelcomeNamed(farmerName),
                description: l10n.farmerDashboardDescription,
              ),

              const SizedBox(height: 16),
              const FarmerMarketPrices(),
              const SizedBox(height: 12),

              Text(
                l10n.quickActions,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _actionCard(
                    context,
                    l10n.addProduct,
                    Icons.add_circle_outline,
                    '/add-product',
                  ),
                  _actionCard(
                    context,
                    l10n.myProducts,
                    Icons.inventory_outlined,
                    '/my-products',
                  ),
                  _actionCard(
                    context,
                    l10n.purchaseRequests,
                    Icons.shopping_cart_outlined,
                    '/manage-requests',
                  ),
                  _actionCard(
                    context,
                    l10n.ratingsReviews,
                    Icons.star_outline,
                    '/ratings-reviews',
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Text(
                l10n.recentRequests,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              StreamBuilder<List<PurchaseRequest>>(
                stream: _requests,
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Text(l10n.authFailed);
                  final requests = snapshot.data;
                  if (requests == null) return const LinearProgressIndicator();
                  if (requests.isEmpty) return Text(l10n.noRequests);
                  return Column(
                    children: [
                      for (final request in requests.take(3))
                        Card(
                          child: ListTile(
                            leading: SizedBox(
                              width: 52,
                              child: LinkedProductImage(
                                key: ValueKey(request.productId),
                                productId: request.productId,
                                height: 52,
                              ),
                            ),
                            title: Text(request.productName),
                            subtitle: Text(
                              requestStatusLabel(l10n, request.status),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.farmerRequestDetails,
                              arguments: request.id,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: const Color(0xFF247A3D),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, '/my-products');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/manage-requests');
          } else if (index == 3) {
            Navigator.pushNamed(context, '/farmer-profile');
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            label: l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.inventory_2_outlined),
            label: l10n.products,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.shopping_bag_outlined),
            label: l10n.requests,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }

  Widget _actionCard(
    BuildContext context,
    String title,
    IconData icon,
    String route,
  ) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF247A3D), size: 30),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
