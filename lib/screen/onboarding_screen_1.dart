import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../widgets/govihub_onboarding.dart';

class OnboardingScreen1 extends StatelessWidget {
  const OnboardingScreen1({super.key, required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubOnboarding(
      step: 1,
      title: l10n.onboardingTitle1,
      description: l10n.onboardingDescription1,
      onContinue: onNext,
    );
  }
}
