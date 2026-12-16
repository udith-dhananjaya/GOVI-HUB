import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

class OnboardingScreen3 extends StatelessWidget {
  final VoidCallback onGetStarted;
  final VoidCallback onBack;

  const OnboardingScreen3({
    super.key,
    required this.onGetStarted,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9F2),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Spacer(),

              Container(
                height: 280,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFDDF4D9), Color(0xFFB5E6A9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(35),
                ),
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.handshake, size: 150, color: Color(0xFF16852B)),
                    Positioned(
                      top: 35,
                      right: 45,
                      child: Icon(
                        Icons.check_circle,
                        size: 45,
                        color: Color(0xFF65B741),
                      ),
                    ),
                    Positioned(
                      bottom: 35,
                      left: 45,
                      child: Icon(
                        Icons.shopping_cart,
                        size: 50,
                        color: Color(0xFF238B36),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              Text(
                l10n.onboardingTitle3,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF176B2C),
                ),
              ),

              const SizedBox(height: 15),

              Text(
                l10n.onboardingDescription3,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  color: Colors.black54,
                ),
              ),

              const Spacer(),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [_dot(false), _dot(false), _dot(true)],
              ),

              const SizedBox(height: 30),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onBack,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF16852B),
                        side: const BorderSide(color: Color(0xFF16852B)),
                        minimumSize: const Size(0, 55),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(l10n.back),
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: onGetStarted,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16852B),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 55),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(l10n.getStarted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(bool active) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5),
      width: active ? 25 : 10,
      height: 10,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF16852B) : Colors.green.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
