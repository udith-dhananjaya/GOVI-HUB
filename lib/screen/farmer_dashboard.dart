import '../routes/app_routes.dart';
import '../services/product_service.dart';
import '../services/purchase_request_service.dart';
import 'request_widgets.dart';
import 'product_widgets.dart';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

class FarmerDashboard extends StatefulWidget {
  const FarmerDashboard({super.key});

  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  late final _products = ProductService.instance.watchOwn();
  late final _requests = PurchaseRequestService.instance
      .watchMine(farmer: true)
      .asBroadcastStream(onCancel: (subscription) => subscription.cancel());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'GoviHub',
          style: TextStyle(
            color: Color(0xFF247A3D),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
              color: Colors.black87,
            ),
            onPressed: () {
              Navigator.pushNamed(context, '/farmer-notifications');
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black87),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF247A3D),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.farmerWelcome,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.welcomeDescription,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Statistics
            Row(
              children: [
                Expanded(
                  child: StreamBuilder<List<Product>>(
                    stream: _products,
                    builder: (context, snapshot) => _statCard(
                      l10n.totalProducts,
                      snapshot.data?.length.toString() ?? '—',
                      Icons.inventory_2_outlined,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StreamBuilder<List<PurchaseRequest>>(
                    stream: _requests,
                    builder: (context, snapshot) => _statCard(
                      l10n.totalRequests,
                      snapshot.data?.length.toString() ?? '—',
                      Icons.shopping_bag_outlined,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              l10n.quickActions,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 14),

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

            const SizedBox(height: 24),

            Text(
              l10n.recentRequests,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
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

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF247A3D), size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(title, style: const TextStyle(color: Colors.grey)),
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
