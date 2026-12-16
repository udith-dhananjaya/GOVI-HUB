import 'package:material_ui/material_ui.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFFF5F9F3)),
        // Keep the horizon behind the cards while only the content scrolls.
        Image.asset(
          'assets/images/govihub_background.png',
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          excludeFromSemantics: true,
        ),
        child,
      ],
    );
  }
}
