import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'govihub_theme.dart';

import '../l10n/app_localizations.dart';
import 'app_background.dart';
import 'farmer_dashboard_card.dart';
import 'farmer_welcome_banner.dart';

export 'govihub_theme.dart' show goviGreen;

class GoviHubScaffold extends StatelessWidget {
  const GoviHubScaffold({
    super.key,
    this.title,
    this.actions,
    this.bottom,
    required this.body,
  });

  final String? title;
  final List<Widget>? actions;
  final Widget? bottom;
  final Widget body;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.pageColor,
    appBar: title == null
        ? null
        : AppBar(
            backgroundColor: context.pageColor,
            foregroundColor: context.headingColor,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            toolbarHeight: math.max(
              60,
              MediaQuery.textScalerOf(context).scale(23) * 2.4 + 8,
            ),
            title: Row(
              spacing: 7,
              children: [
                const GoviHubLeafMark(),
                Expanded(
                  child: Text(
                    title!,
                    maxLines: 2,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                    ),
                  ),
                ),
              ],
            ),
            actions: actions,
          ),
    body: AppBackground(
      child: SafeArea(top: title == null, child: body),
    ),
    bottomNavigationBar: bottom,
  );
}

class GoviHubScroll extends StatelessWidget {
  const GoviHubScroll({super.key, required this.children, this.center = false});

  final List<Widget> children;
  final bool center;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 620,
            minHeight: center ? math.max(0, constraints.maxHeight - 36) : 0,
          ),
          child: Column(
            mainAxisAlignment: center
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class GoviHubCard extends StatelessWidget {
  const GoviHubCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) =>
      FarmerDashboardCard(onTap: onTap, padding: padding, child: child);
}

class GoviHubHeading extends StatelessWidget {
  const GoviHubHeading(this.text, {super.key, this.large = false});
  final String text;
  final bool large;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: TextStyle(
        color: context.headingColor,
        fontSize: large ? 26 : 20,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class GoviHubBrand extends StatelessWidget {
  const GoviHubBrand({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 7,
    children: [
      const GoviHubLeafMark(),
      Text(
        AppLocalizations.of(context)!.appTitle,
        style: TextStyle(
          color: context.headingColor,
          fontSize: 34,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

InputDecoration goviField(
  BuildContext context,
  String label, {
  IconData? icon,
  Widget? suffix,
  String? hint,
  bool required = false,
}) => InputDecoration(
  labelText: required ? '$label *' : label,
  hintText: hint,
  prefixIcon: icon == null ? null : Icon(icon, color: context.accentColor),
  suffixIcon: suffix,
  labelStyle: TextStyle(fontSize: 16, color: context.mutedColor),
  floatingLabelStyle: TextStyle(
    color: context.headingColor,
    fontWeight: FontWeight.w700,
  ),
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
  filled: true,
  fillColor: context.tone(const Color(0xFFF8FBF7), context.panelColor),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(
      color: context.tone(
        const Color(0xFFB8C8B9),
        Theme.of(context).colorScheme.outline,
      ),
    ),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: context.accentColor, width: 2),
  ),
  errorMaxLines: 5,
);

class GoviHubButton extends StatelessWidget {
  const GoviHubButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.busy = false,
    this.secondary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        if (busy)
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: secondary ? context.headingColor : context.accentColor,
            ),
          )
        else if (icon != null)
          Icon(icon),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(15)),
    );
    const textStyle = TextStyle(fontSize: 17, fontWeight: FontWeight.w800);
    const padding = EdgeInsets.symmetric(horizontal: 14, vertical: 11);
    final action = busy ? null : onPressed;
    return secondary
        ? OutlinedButton(
            onPressed: action,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 50),
              padding: padding,
              shape: shape,
              textStyle: textStyle,
              foregroundColor: context.headingColor,
              backgroundColor: context.panelColor,
              side: BorderSide(color: context.accentColor),
            ),
            child: child,
          )
        : FilledButton(
            onPressed: action,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 50),
              padding: padding,
              shape: shape,
              textStyle: textStyle,
              backgroundColor: context.accentColor,
              foregroundColor: context.tone(Colors.white, context.pageColor),
            ),
            child: child,
          );
  }
}

class GoviHubNotice extends StatelessWidget {
  const GoviHubNotice(
    this.message, {
    super.key,
    this.icon = Icons.eco_outlined,
  });
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => GoviHubCard(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Icon(icon, color: context.accentColor, size: 34),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: context.mutedColor),
        ),
      ],
    ),
  );
}
