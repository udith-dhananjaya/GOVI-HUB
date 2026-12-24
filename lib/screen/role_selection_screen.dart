import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../widgets/customer_welcome_banner.dart';
import '../widgets/farmer_welcome_banner.dart';
import '../widgets/govihub_ui.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({
    super.key,
    required this.onFarmer,
    required this.onCustomer,
    required this.onLogin,
  });

  final VoidCallback onFarmer;
  final VoidCallback onCustomer;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubScaffold(
      title: l10n.chooseRole,
      body: GoviHubScroll(
        children: [
          const GoviHubBrand(),
          GoviHubHeading(l10n.roleWelcomeTitle, large: true),
          _RoleCard(
            title: l10n.farmer,
            description: l10n.roleFarmerDescription,
            portrait: const FarmerPortrait(),
            onTap: onFarmer,
          ),
          _RoleCard(
            title: l10n.customer,
            description: l10n.roleCustomerDescription,
            portrait: const CustomerPortrait(),
            onTap: onCustomer,
          ),
          GoviHubButton(label: l10n.login, secondary: true, onPressed: onLogin),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.description,
    required this.portrait,
    required this.onTap,
  });
  final String title;
  final String description;
  final CustomPainter portrait;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GoviHubCard(
    onTap: onTap,
    child: Row(
      spacing: 10,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              GoviHubHeading(title),
              Text(
                description,
                style: TextStyle(fontSize: 16, color: context.mutedColor),
              ),
              Icon(Icons.arrow_forward, color: context.accentColor),
            ],
          ),
        ),
        ExcludeSemantics(
          child: SizedBox(
            width: 88,
            height: 94,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ColoredBox(
                color: context.selectedColor,
                child: CustomPaint(painter: portrait),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
