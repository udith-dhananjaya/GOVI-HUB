import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  static const String languageKey = 'selected_language';

  // Save selected language
  static Future<void> saveLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(languageKey, languageCode);
  }

  // Get saved language
  static Future<Locale> getSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();

    final languageCode = prefs.getString(languageKey) ?? 'en';

    return Locale(languageCode);
  }
}
