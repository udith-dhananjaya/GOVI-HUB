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
  const FarmerDashboard({
    super.key,
    this.farmerName,
    this.requests,
    this.marketPricesLoader,
  });

  final String? farmerName;
  final Stream<List<PurchaseRequest>>? requests;
  final MarketPricesLoader? marketPricesLoader;

  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  late final _requests =
      widget.requests ??
      PurchaseRequestService.instance.watchMine(farmer: true);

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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final landscapeGap = (constraints.maxHeight * .047).clamp(
              18.0,
              38.0,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 5, 16, 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FarmerWelcomeBanner(
                        greeting: farmerName.isEmpty
                            ? l10n.farmerWelcome
                            : l10n.farmerWelcomeNamed(farmerName),
                        description: l10n.farmerDashboardDescription,
                      ),
                      const SizedBox(height: 18),
                      FarmerSectionHeading(l10n.quickActions),
                      const SizedBox(height: 8),
                      const _QuickActions(),
                      SizedBox(height: landscapeGap),
                      FarmerMarketPrices(loader: widget.marketPricesLoader),
                      const SizedBox(height: 17),
                      FarmerSectionHeading(l10n.recentRequests),
                      const SizedBox(height: 8),
                      _RecentRequests(stream: _requests),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const _FarmerNavigation(),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actions = [
      _QuickAction(
        label: l10n.addProduct,
        icon: Icons.add_box_rounded,
        color: const Color(0xFF43A047),
        route: AppRoutes.addProduct,
      ),
      _QuickAction(
        label: l10n.myProducts,
        icon: Icons.inventory_2_outlined,
        color: const Color(0xFFF59E0B),
        route: AppRoutes.myProducts,
      ),
      _QuickAction(
        label: l10n.purchaseRequests,
        icon: Icons.shopping_cart_outlined,
        color: const Color(0xFF3B82F6),
        route: AppRoutes.manageRequests,
      ),
      _QuickAction(
        label: l10n.ratingsReviews,
        icon: Icons.star_border_rounded,
        color: const Color(0xFFEAB308),
        route: AppRoutes.ratingsReviews,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final largeText = MediaQuery.textScalerOf(context).scale(14) > 27;
        if (constraints.maxWidth < (largeText ? 340 : 270)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: actions,
          );
        }
        return Column(
          spacing: 8,
          children: [
            for (var index = 0; index < actions.length; index += 2)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Expanded(child: actions[index]),
                    Expanded(child: actions[index + 1]),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.route,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String route;

  @override
  Widget build(BuildContext context) => FarmerDashboardCard(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    onTap: () => Navigator.pushNamed(context, route),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        spacing: 8,
        children: [
          Icon(icon, color: color, size: 28),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: farmerText,
                fontWeight: FontWeight.w800,
                height: 1.2,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _RecentRequests extends StatelessWidget {
  const _RecentRequests({required this.stream});

  final Stream<List<PurchaseRequest>> stream;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<List<PurchaseRequest>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return FarmerDashboardCard(child: Text(l10n.authFailed));
        }
        final requests = snapshot.data;
        if (requests == null) {
          return const LinearProgressIndicator(color: farmerGreen);
        }
        if (requests.isEmpty) {
          return FarmerDashboardCard(child: Text(l10n.noRequests));
        }
        return Column(
          spacing: 8,
          children: [
            for (final request in requests.take(3))
              _RecentRequestCard(key: ValueKey(request.id), request: request),
          ],
        );
      },
    );
  }
}

class _RecentRequestCard extends StatelessWidget {
  const _RecentRequestCard({super.key, required this.request});

  final PurchaseRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FarmerDashboardCard(
      padding: const EdgeInsets.all(8),
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.farmerRequestDetails,
        arguments: request.id,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final inlineBadge =
              constraints.maxWidth >= 296 &&
              MediaQuery.textScalerOf(context).scale(13) < 20;
          final badge = _RequestBadge(status: request.status);
          return Row(
            spacing: 8,
            children: [
              SizedBox(
                width: 52,
                child: LinkedProductImage(
                  key: ValueKey(request.productId),
                  productId: request.productId,
                  height: 48,
                ),
              ),
              Expanded(
                child: Column(
                  spacing: 3,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.productName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: farmerText,
                      ),
                    ),
                    Text(
                      l10n.farmerRequestSubtitle,
                      style: const TextStyle(
                        color: farmerSecondaryText,
                        fontSize: 12,
                      ),
                    ),
                    if (!inlineBadge) badge,
                  ],
                ),
              ),
              if (inlineBadge)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * .32,
                  ),
                  child: badge,
                ),
              const Icon(Icons.chevron_right, size: 19, color: farmerDarkGreen),
            ],
          );
        },
      ),
    );
  }
}

class _RequestBadge extends StatelessWidget {
  const _RequestBadge({required this.status});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      RequestStatus.accepted => (const Color(0xFFDEF0CC), farmerDarkGreen),
      RequestStatus.pending => (
        const Color(0xFFFFEAD5),
        const Color(0xFF984400),
      ),
      RequestStatus.rejected => (
        const Color(0xFFFFE3E3),
        const Color(0xFFA21D28),
      ),
      RequestStatus.completed => (
        const Color(0xFFE0EEFF),
        const Color(0xFF1E4A8D),
      ),
      RequestStatus.cancelled => (
        const Color(0xFFEDEFF1),
        const Color(0xFF45505B),
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          requestStatusLabel(AppLocalizations.of(context)!, status),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            height: 1.15,
            color: foreground,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _FarmerNavigation extends StatelessWidget {
  const _FarmerNavigation();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const routes = [
      AppRoutes.farmerDashboard,
      AppRoutes.myProducts,
      AppRoutes.manageRequests,
      AppRoutes.farmerProfile,
    ];
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE4EADF))),
        boxShadow: [
          BoxShadow(
            color: Color(0x111B4223),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.white,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: farmerDarkGreen,
        unselectedItemColor: const Color(0xFF59616A),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        iconSize: 24,
        onTap: (index) {
          if (index != 0) Navigator.pushNamed(context, routes[index]);
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: l10n.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.inventory_2_outlined),
            label: l10n.products,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.shopping_cart_outlined),
            label: l10n.requests,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline_rounded),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }
}
