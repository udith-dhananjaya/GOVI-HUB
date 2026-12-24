import 'package:material_ui/material_ui.dart';

import 'govihub_theme.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: context.pageColor),
        // Keep the horizon behind the cards while only the content scrolls.
        Image.asset(
          'assets/images/govihub_background.png',
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          excludeFromSemantics: true,
        ),
        if (context.isDark)
          ColoredBox(color: context.pageColor.withValues(alpha: .91)),
        child,
      ],
    );
  }
}
