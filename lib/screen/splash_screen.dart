import 'package:material_ui/material_ui.dart';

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
                  style: const TextStyle(
                    color: goviMuted,
                    fontSize: 18,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (onContinue == null)
            const Center(child: CircularProgressIndicator(color: goviGreen))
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
