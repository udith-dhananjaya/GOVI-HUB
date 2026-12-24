import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/purchase_request_service.dart';
import '../widgets/app_background.dart';
import '../widgets/dashboard_chrome.dart';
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

    return Scaffold(
      backgroundColor: context.tone(const Color(0xFFF5F9F3), context.pageColor),
      appBar: dashboardHeader(
        context,
        subtitle: l10n.farmerDashboard,
        notificationsRoute: AppRoutes.farmerNotifications,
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
      bottomNavigationBar: const DashboardNavigation(
        productsRoute: AppRoutes.myProducts,
        requestsRoute: AppRoutes.manageRequests,
        profileRoute: AppRoutes.farmerProfile,
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DashboardQuickActions(
      actions: [
        DashboardQuickAction(
          label: l10n.addProduct,
          icon: Icons.add_box_rounded,
          color: context.tone(const Color(0xFF43A047), context.successColor),
          route: AppRoutes.addProduct,
        ),
        DashboardQuickAction(
          label: l10n.myProducts,
          icon: Icons.inventory_2_outlined,
          color: context.tone(const Color(0xFFF59E0B), context.warningColor),
          route: AppRoutes.myProducts,
        ),
        DashboardQuickAction(
          label: l10n.purchaseRequests,
          icon: Icons.shopping_cart_outlined,
          color: context.tone(const Color(0xFF3B82F6), context.infoColor),
          route: AppRoutes.manageRequests,
        ),
        DashboardQuickAction(
          label: l10n.ratingsReviews,
          icon: Icons.star_border_rounded,
          color: context.tone(const Color(0xFFEAB308), context.warningColor),
          route: AppRoutes.ratingsReviews,
        ),
      ],
    );
  }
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
          return LinearProgressIndicator(color: context.accentColor);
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
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: context.inkColor,
                      ),
                    ),
                    Text(
                      l10n.farmerRequestSubtitle,
                      style: TextStyle(
                        color: context.tone(
                          const Color(0xFF667085),
                          const Color(0xFFB0BEB3),
                        ),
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
              Icon(Icons.chevron_right, size: 19, color: context.headingColor),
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
      RequestStatus.accepted => (
        context.tone(const Color(0xFFDEF0CC), context.selectedColor),
        context.headingColor,
      ),
      RequestStatus.pending => (
        context.tone(const Color(0xFFFFEAD5), context.selectedColor),
        context.tone(const Color(0xFF984400), context.warningColor),
      ),
      RequestStatus.rejected => (
        context.tone(
          const Color(0xFFFFE3E3),
          Theme.of(context).colorScheme.errorContainer,
        ),
        context.tone(const Color(0xFFA21D28), context.dangerColor),
      ),
      RequestStatus.completed => (
        context.tone(const Color(0xFFE0EEFF), context.selectedColor),
        context.tone(const Color(0xFF1E4A8D), context.infoColor),
      ),
      RequestStatus.cancelled => (
        context.tone(const Color(0xFFEDEFF1), context.selectedColor),
        context.tone(const Color(0xFF45505B), context.mutedColor),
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
