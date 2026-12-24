import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import 'farmer_dashboard_card.dart';
import 'farmer_welcome_banner.dart';

AppBar dashboardHeader(
  BuildContext context, {
  required String subtitle,
  required String notificationsRoute,
}) {
  final l10n = AppLocalizations.of(context)!;
  final textScaler = MediaQuery.textScalerOf(context);
  return AppBar(
    backgroundColor: context.tone(const Color(0xFFF7FAF1), context.pageColor),
    surfaceTintColor: Colors.transparent,
    foregroundColor: context.headingColor,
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
                style: TextStyle(
                  color: context.headingColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                  height: 1.05,
                ),
              ),
              Text(
                subtitle,
                textScaler: textScaler.clamp(maxScaleFactor: 1.6),
                style: TextStyle(
                  color: context.headingColor,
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
        onPressed: () => Navigator.pushNamed(context, notificationsRoute),
      ),
      IconButton(
        tooltip: l10n.settings,
        icon: const Icon(Icons.settings_outlined),
        onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
      ),
      const SizedBox(width: 4),
    ],
  );
}

class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({super.key, required this.actions});

  final List<DashboardQuickAction> actions;

  @override
  Widget build(BuildContext context) {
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
                    if (index + 1 < actions.length)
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

class DashboardQuickAction extends StatelessWidget {
  const DashboardQuickAction({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.route,
    this.arguments,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String route;
  final Object? arguments;

  @override
  Widget build(BuildContext context) => FarmerDashboardCard(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    onTap: () => Navigator.pushNamed(context, route, arguments: arguments),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        spacing: 8,
        children: [
          Icon(icon, color: color, size: 28),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: context.inkColor,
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

class DashboardNavigation extends StatelessWidget {
  const DashboardNavigation({
    super.key,
    required this.productsRoute,
    required this.requestsRoute,
    required this.profileRoute,
    this.productsArguments,
  });

  final String productsRoute;
  final String requestsRoute;
  final String profileRoute;
  final Object? productsArguments;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final routes = [productsRoute, requestsRoute, profileRoute];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.panelColor,
        border: Border(
          top: BorderSide(
            color: context.tone(const Color(0xFFE4EADF), context.borderColor),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x111B4223),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        backgroundColor: context.panelColor,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: context.headingColor,
        unselectedItemColor: context.tone(
          const Color(0xFF59616A),
          context.mutedColor,
        ),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        iconSize: 24,
        onTap: (index) {
          if (index == 0) return;
          Navigator.pushNamed(
            context,
            routes[index - 1],
            arguments: index == 1 ? productsArguments : null,
          );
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
