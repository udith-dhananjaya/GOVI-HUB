import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../widgets/govihub_ui.dart';

class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({
    super.key,
    required this.currentLocale,
    required this.onLanguageChanged,
  });

  final Locale currentLocale;
  final ValueChanged<Locale> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languages = [
      ('en', 'English', l10n.english),
      ('si', 'සිංහල', l10n.sinhala),
      ('ta', 'தமிழ்', l10n.tamil),
    ];
    return GoviHubScaffold(
      title: l10n.language,
      body: RadioGroup<String>(
        groupValue: (Localizations.maybeLocaleOf(context) ?? currentLocale)
            .languageCode,
        onChanged: (value) {
          if (value != null) onLanguageChanged(Locale(value));
        },
        child: GoviHubScroll(
          children: [
            GoviHubHeading(l10n.chooseYourLanguage, large: true),
            Text(l10n.languageDescription),
            for (final (code, nativeName, name) in languages)
              GoviHubCard(
                padding: EdgeInsets.zero,
                child: RadioListTile(
                  value: code,
                  title: Text(nativeName),
                  subtitle: name == nativeName ? null : Text(name),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
