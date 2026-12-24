import 'package:material_ui/material_ui.dart';

import 'govihub_theme.dart';

import '../l10n/app_localizations.dart';
import 'customer_welcome_banner.dart';
import 'farmer_welcome_banner.dart';
import 'govihub_ui.dart';

class GoviHubOnboarding extends StatelessWidget {
  const GoviHubOnboarding({
    super.key,
    required this.step,
    required this.title,
    required this.description,
    required this.onContinue,
    this.onBack,
  });

  final int step;
  final String title;
  final String description;
  final VoidCallback onContinue;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubScaffold(
      body: GoviHubScroll(
        center: true,
        children: [
          const GoviHubBrand(),
          GoviHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                _OnboardingArt(step: step),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      color: context.headingColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.mutedColor,
                    fontSize: 16,
                    height: 1.35,
                  ),
                ),
                Semantics(
                  label: l10n.onboardingProgress(step),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 7,
                    children: [
                      for (var page = 1; page <= 3; page++)
                        Container(
                          width: step == page ? 28 : 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: step == page
                                ? context.accentColor
                                : context.tone(
                                    const Color(0xFFB9D1B7),
                                    context.borderColor,
                                  ),
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          GoviHubButton(
            label: step == 3 ? l10n.getStarted : l10n.next,
            icon: Icons.arrow_forward,
            onPressed: onContinue,
          ),
          if (onBack != null)
            GoviHubButton(label: l10n.back, secondary: true, onPressed: onBack),
        ],
      ),
    );
  }
}

// The onboarding scenes compose the same locally drawn people and produce used elsewhere.
class _OnboardingArt extends StatelessWidget {
  const _OnboardingArt({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: 1.75,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: context.isDark
                  ? const [Color(0xFF1C2B21), Color(0xFF344E3A)]
                  : const [Color(0xFFEAF4D9), Color(0xFF8CB674)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: step == 2
              ? Row(
                  children: [
                    for (final crop in ['tomato', 'carrot', 'cabbage'])
                      Expanded(
                        child: Image.asset(
                          'assets/images/market/$crop.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (step == 1)
                      const Expanded(
                        child: CustomPaint(painter: FarmerPortrait()),
                      ),
                    if (step == 3)
                      const Expanded(
                        child: CustomPaint(painter: CustomerPortrait()),
                      ),
                    Center(
                      child: Icon(
                        step == 1
                            ? Icons.eco_outlined
                            : Icons.handshake_outlined,
                        color: context.headingColor,
                        size: 34,
                      ),
                    ),
                    if (step == 1)
                      const Expanded(
                        child: CustomPaint(painter: CustomerPortrait()),
                      ),
                    if (step == 3)
                      const Expanded(
                        child: CustomPaint(painter: FarmerPortrait()),
                      ),
                  ],
                ),
        ),
      ),
    ),
  );
}
