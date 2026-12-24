import 'package:material_ui/material_ui.dart';

const goviGreen = Color(0xFF247A3D);

/// Semantic colors used by cards, banners, controls, and status indicators.
extension GoviHubColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color tone(Color light, Color dark) => isDark ? dark : light;
  Color get pageColor => tone(const Color(0xFFF5F9F3), const Color(0xFF101B14));
  Color get panelColor => tone(Colors.white, const Color(0xFF1C2B21));
  Color get cardColor => tone(Colors.white, const Color(0xFF24382A));
  Color get accentColor => tone(goviGreen, const Color(0xFF66BB6A));
  Color get headingColor =>
      tone(const Color(0xFF185A2B), const Color(0xFF9FDBA4));
  Color get selectedColor =>
      tone(const Color(0xFFE8F5E9), const Color(0xFF344E3A));
  Color get inkColor => tone(const Color(0xFF202020), const Color(0xFFF1F5F2));
  Color get mutedColor =>
      tone(const Color(0xFF546158), const Color(0xFFB0BEB3));
  Color get supportingColor =>
      tone(const Color(0xFF667085), const Color(0xFFB0BEB3));
  Color get borderColor =>
      tone(const Color(0xFFE3EBDE), const Color(0xFF344A39));
  Color get successColor =>
      tone(const Color(0xFF2E7D32), const Color(0xFF81C784));
  Color get warningColor =>
      tone(const Color(0xFFA65F00), const Color(0xFFFFB74D));
  Color get dangerColor =>
      tone(const Color(0xFFC62828), const Color(0xFFEF9A9A));
  Color get infoColor => tone(const Color(0xFF1565C0), const Color(0xFF90CAF9));
}

final goviHubLightTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: goviGreen).copyWith(
    primary: const Color(0xFF185A2B),
    onPrimary: Colors.white,
    surface: Colors.white,
    error: const Color(0xFFC62828),
  ),
);

final goviHubDarkTheme = _darkTheme();

ThemeData _darkTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF66BB6A),
        brightness: Brightness.dark,
      ).copyWith(
        primary: const Color(0xFF66BB6A),
        onPrimary: const Color(0xFF101B14),
        primaryContainer: const Color(0xFF26472D),
        onPrimaryContainer: const Color(0xFFE2F7E5),
        secondaryContainer: const Color(0xFF344E3A),
        onSecondaryContainer: const Color(0xFFF1F5F2),
        surface: const Color(0xFF1C2B21),
        surfaceContainerLowest: const Color(0xFF101B14),
        surfaceContainerLow: const Color(0xFF1C2B21),
        surfaceContainer: const Color(0xFF24382A),
        surfaceContainerHigh: const Color(0xFF2B4231),
        surfaceContainerHighest: const Color(0xFF344A39),
        onSurface: const Color(0xFFF1F5F2),
        onSurfaceVariant: const Color(0xFFB0BEB3),
        outline: const Color(0xFF849C89),
        outlineVariant: const Color(0xFF344A39),
        error: const Color(0xFFEF9A9A),
        onError: const Color(0xFF341512),
        errorContainer: const Color(0xFF572927),
        onErrorContainer: const Color(0xFFFFDDDA),
      );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surfaceContainerLowest,
    cardTheme: CardThemeData(
      color: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
    ),
    dialogTheme: DialogThemeData(backgroundColor: scheme.surfaceContainer),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainer,
    ),
    popupMenuTheme: PopupMenuThemeData(color: scheme.surfaceContainer),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
