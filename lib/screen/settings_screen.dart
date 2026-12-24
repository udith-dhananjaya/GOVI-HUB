import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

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
    this.appearance,
    this.onAppearanceChanged,
  });

  final Future<void> Function() onLogout;
  final UserProfile? profile;
  final Stream<UserProfile?>? profiles;
  final ValueListenable<ThemeMode>? appearance;
  final Future<void> Function(ThemeMode)? onAppearanceChanged;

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
                    context.accentColor,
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
                        context.accentColor,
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
                  context.tone(const Color(0xFF245D96), context.infoColor),
                  AppRoutes.languageSettings,
                  subtitle: languageName,
                ),
                if (role != null)
                  _link(
                    context,
                    l10n.notifications,
                    Icons.notifications_none,
                    context.warningColor,
                    farmer
                        ? AppRoutes.farmerNotifications
                        : AppRoutes.customerNotifications,
                  ),
              ],
            ),
          ),
          if (widget.appearance case final appearance?) ...[
            GoviHubHeading(l10n.appearance),
            GoviHubCard(
              padding: EdgeInsets.zero,
              child: ValueListenableBuilder(
                valueListenable: appearance,
                builder: (context, mode, _) => ListTile(
                  leading: Icon(_appearanceIcon(mode)),
                  title: Text(_appearanceLabel(l10n, mode)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _chooseAppearance,
                ),
              ),
            ),
          ],
          GoviHubHeading(l10n.helpSupport),
          GoviHubCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _link(
                  context,
                  l10n.faq,
                  Icons.help_outline,
                  context.tone(const Color(0xFF166D65), context.accentColor),
                  AppRoutes.helpSupport,
                ),
                _link(
                  context,
                  l10n.aboutGoviHub,
                  Icons.info_outline,
                  context.accentColor,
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

  Future<void> _chooseAppearance() async {
    final l10n = AppLocalizations.of(context)!;
    final selected = await showDialog<ThemeMode>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.appearance),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        content: RadioGroup<ThemeMode>(
          groupValue: widget.appearance!.value,
          onChanged: (mode) {
            if (mode != null) Navigator.pop(context, mode);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final mode in [
                ThemeMode.light,
                ThemeMode.dark,
                ThemeMode.system,
              ])
                RadioListTile(
                  value: mode,
                  secondary: Icon(_appearanceIcon(mode)),
                  title: Text(_appearanceLabel(l10n, mode)),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
    if (selected == null || !mounted) return;
    try {
      await widget.onAppearanceChanged?.call(selected);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.appearanceSaveFailed)));
      }
    }
  }

  IconData _appearanceIcon(ThemeMode mode) => switch (mode) {
    ThemeMode.light => Icons.light_mode_outlined,
    ThemeMode.dark => Icons.dark_mode_outlined,
    ThemeMode.system => Icons.devices_outlined,
  };

  String _appearanceLabel(AppLocalizations l10n, ThemeMode mode) =>
      switch (mode) {
        ThemeMode.light => l10n.appearanceLight,
        ThemeMode.dark => l10n.appearanceDark,
        ThemeMode.system => l10n.appearanceSystem,
      };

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
