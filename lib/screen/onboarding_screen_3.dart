import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../widgets/govihub_onboarding.dart';

class OnboardingScreen3 extends StatelessWidget {
  const OnboardingScreen3({
    super.key,
    required this.onGetStarted,
    required this.onBack,
  });
  final VoidCallback onGetStarted;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubOnboarding(
      step: 3,
      title: l10n.onboardingTitle3,
      description: l10n.onboardingDescription3,
      onContinue: onGetStarted,
      onBack: onBack,
    );
  }
}
