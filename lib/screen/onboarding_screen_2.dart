import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../widgets/govihub_onboarding.dart';

class OnboardingScreen2 extends StatelessWidget {
  const OnboardingScreen2({
    super.key,
    required this.onNext,
    required this.onBack,
  });
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubOnboarding(
      step: 2,
      title: l10n.onboardingTitle2,
      description: l10n.onboardingDescription2,
      onContinue: onNext,
      onBack: onBack,
    );
  }
}
