import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppearanceService {
  static const preferenceKey = 'govihub_theme_mode';

  static Future<ThemeMode> load() async {
    final preferences = await SharedPreferences.getInstance();
    return switch (preferences.get(preferenceKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static Future<void> save(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(preferenceKey, mode.name)) {
      throw StateError('Could not store the appearance preference');
    }
  }
}
