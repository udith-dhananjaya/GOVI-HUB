import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

class LanguageSettingsScreen extends StatelessWidget {
  final Locale currentLocale;
  final ValueChanged<Locale> onLanguageChanged;

  const LanguageSettingsScreen({
    super.key,
    required this.currentLocale,
    required this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Get currently active language
    final activeLocale = Localizations.localeOf(context);

    final languages = [
      {
        'name': 'English',
        'nativeName': l10n.english,
        'locale': const Locale('en'),
        'flag': '🇬🇧',
      },
      {
        'name': 'Sinhala',
        'nativeName': l10n.sinhala,
        'locale': const Locale('si'),
        'flag': '🇱🇰',
      },
      {
        'name': 'Tamil',
        'nativeName': l10n.tamil,
        'locale': const Locale('ta'),
        'flag': '🇱🇰',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),

      appBar: AppBar(
        title: Text(l10n.language),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: RadioGroup<Locale>(
        groupValue: activeLocale,
        onChanged: (value) {
          if (value != null) onLanguageChanged(value);
        },
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // TITLE
              Text(
                l10n.chooseYourLanguage,

                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                l10n.languageDescription,
                style: const TextStyle(fontSize: 15, color: Colors.black54),
              ),

              const SizedBox(height: 25),

              // LANGUAGE OPTIONS
              ...languages.map((language) {
                final locale = language['locale'] as Locale;

                return Card(
                  elevation: 2,

                  margin: const EdgeInsets.only(bottom: 15),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: RadioListTile<Locale>(
                    value: locale,

                    activeColor: Colors.green,

                    title: Text(
                      language['nativeName'] as String,

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    subtitle: Text(language['name'] as String),

                    secondary: Text(
                      language['flag'] as String,

                      style: const TextStyle(fontSize: 27),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
