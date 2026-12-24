import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../widgets/govihub_ui.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.onContinue});

  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubScaffold(
      body: GoviHubScroll(
        center: true,
        children: [
          GoviHubCard(
            child: Column(
              spacing: 12,
              children: [
                const GoviHubBrand(),
                Text(
                  l10n.splashTagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.mutedColor,
                    fontSize: 18,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (onContinue == null)
            Center(child: CircularProgressIndicator(color: context.accentColor))
          else
            GoviHubButton(
              label: l10n.getStarted,
              icon: Icons.arrow_forward,
              onPressed: onContinue,
            ),
        ],
      ),
    );
  }
}
