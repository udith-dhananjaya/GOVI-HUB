import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'language_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  final Locale currentLocale;
  final Future<void> Function() onLogout;
  final ValueChanged<Locale> onLanguageChanged;

  const SettingsScreen({
    super.key,
    required this.currentLocale,
    required this.onLogout,
    required this.onLanguageChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool darkModeEnabled = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Get currently selected language
    final activeLocale = Localizations.localeOf(context);

    String languageName;

    if (activeLocale.languageCode == 'si') {
      languageName = l10n.sinhala;
    } else if (activeLocale.languageCode == 'ta') {
      languageName = l10n.tamil;
    } else {
      languageName = l10n.english;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),

      appBar: AppBar(
        title: Text(l10n.settings),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [
          // SETTINGS TITLE
          Text(
            l10n.settings,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          // GENERAL SETTINGS
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),

            child: Column(
              children: [
                // LANGUAGE
                ListTile(
                  leading: const Icon(
                    Icons.language,
                    color: Colors.green,
                    size: 28,
                  ),

                  title: Text(l10n.language),

                  subtitle: Text(languageName),

                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LanguageSettingsScreen(
                          currentLocale: Localizations.localeOf(context),
                          onLanguageChanged: widget.onLanguageChanged,
                        ),
                      ),
                    );
                  },
                ),

                const Divider(height: 1),

                // NOTIFICATIONS
                SwitchListTile(
                  secondary: const Icon(
                    Icons.notifications,
                    color: Colors.green,
                  ),

                  title: Text(l10n.notifications),

                  value: notificationsEnabled,

                  activeThumbColor: Colors.green,

                  onChanged: (value) {
                    setState(() {
                      notificationsEnabled = value;
                    });
                  },
                ),

                const Divider(height: 1),

                // DARK MODE
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode, color: Colors.green),

                  title: Text(l10n.darkMode),

                  value: darkModeEnabled,

                  activeThumbColor: Colors.green,

                  onChanged: (value) {
                    setState(() {
                      darkModeEnabled = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // HELP AND SUPPORT
          Text(
            l10n.helpSupport,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),

            child: Column(
              children: [
                // HELP
                ListTile(
                  leading: const Icon(Icons.help_outline, color: Colors.green),

                  title: Text(l10n.helpSupport),

                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),

                  onTap: () {
                    Navigator.pushNamed(context, '/help-support');
                  },
                ),

                const Divider(height: 1),

                // ABOUT
                ListTile(
                  leading: const Icon(Icons.info_outline, color: Colors.green),

                  title: Text(l10n.about),

                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),

                  onTap: () {
                    Navigator.pushNamed(context, '/about');
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // LOGOUT BUTTON
          SizedBox(
            height: 52,

            child: ElevatedButton.icon(
              onPressed: widget.onLogout,

              icon: const Icon(Icons.logout),

              label: Text(l10n.logout),

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
