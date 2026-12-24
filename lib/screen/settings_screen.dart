import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/user_profile_service.dart';
import '../widgets/govihub_ui.dart';
import 'profile_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.onLogout,
    this.profile,
    this.profiles,
  });

  final Future<void> Function() onLogout;
  final UserProfile? profile;
  final Stream<UserProfile?>? profiles;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final _profiles =
      widget.profiles ??
      (widget.profile == null
          ? null
          : UserProfileService.instance.watch(widget.profile!.uid));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageName = switch (Localizations.localeOf(context).languageCode) {
      'si' => l10n.sinhala,
      'ta' => l10n.tamil,
      _ => l10n.english,
    };
    final role = widget.profile?.role;
    final farmer = role == UserRole.farmer;

    return GoviHubScaffold(
      title: l10n.settings,
      body: GoviHubScroll(
        children: [
          if (role != null) ...[
            GoviHubHeading(l10n.accountSection),
            GoviHubCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _link(
                    context,
                    l10n.myProfile,
                    Icons.person_outline,
                    goviGreen,
                    farmer
                        ? AppRoutes.farmerProfile
                        : AppRoutes.customerProfile,
                  ),
                  StreamBuilder<UserProfile?>(
                    stream: _profiles,
                    builder: (context, snapshot) {
                      final profile = snapshot.data;
                      return _link(
                        context,
                        l10n.editProfileTitle,
                        Icons.edit_outlined,
                        goviGreen,
                        farmer
                            ? AppRoutes.editFarmerProfile
                            : AppRoutes.editCustomerProfile,
                        arguments: profile,
                        enabled: profile != null,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
          GoviHubHeading(l10n.preferences),
          GoviHubCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _link(
                  context,
                  l10n.language,
                  Icons.language,
                  const Color(0xFF245D96),
                  AppRoutes.languageSettings,
                  subtitle: languageName,
                ),
                if (role != null)
                  _link(
                    context,
                    l10n.notifications,
                    Icons.notifications_none,
                    const Color(0xFFA65F00),
                    farmer
                        ? AppRoutes.farmerNotifications
                        : AppRoutes.customerNotifications,
                  ),
              ],
            ),
          ),
          GoviHubHeading(l10n.helpSupport),
          GoviHubCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _link(
                  context,
                  l10n.faq,
                  Icons.help_outline,
                  const Color(0xFF166D65),
                  AppRoutes.helpSupport,
                ),
                _link(
                  context,
                  l10n.aboutGoviHub,
                  Icons.info_outline,
                  goviGreen,
                  AppRoutes.about,
                ),
              ],
            ),
          ),
          GoviHubHeading(l10n.sessionSection),
          GoviHubCard(
            padding: EdgeInsets.zero,
            child: ProfileLogout(onLogout: widget.onLogout),
          ),
        ],
      ),
    );
  }

  Widget _link(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    String route, {
    String? subtitle,
    Object? arguments,
    bool enabled = true,
  }) => ListTile(
    enabled: enabled,
    leading: Icon(icon, color: enabled ? color : null),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle),
    trailing: const Icon(Icons.chevron_right),
    onTap: enabled
        ? () => Navigator.pushNamed(context, route, arguments: arguments)
        : null,
  );
}
