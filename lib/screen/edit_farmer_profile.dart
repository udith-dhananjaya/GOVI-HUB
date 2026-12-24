import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../services/user_profile_service.dart';
import '../widgets/govihub_ui.dart';
import 'profile_widgets.dart';

class EditFarmerProfileScreen extends StatefulWidget {
  const EditFarmerProfileScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<EditFarmerProfileScreen> createState() =>
      _EditFarmerProfileScreenState();
}

class _EditFarmerProfileScreenState extends State<EditFarmerProfileScreen> {
  late final _publicProfile = UserProfileService.instance
      .watchFarmer(widget.profile.uid)
      .first;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FarmerPublicProfile?>(
      future: _publicProfile,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return GoviHubScaffold(
            body: Center(
              child: CircularProgressIndicator(color: context.accentColor),
            ),
          );
        }
        if (snapshot.hasError) {
          final l10n = AppLocalizations.of(context)!;
          return GoviHubScaffold(
            title: l10n.edit,
            body: GoviHubScroll(
              center: true,
              children: [
                GoviHubNotice(
                  l10n.profileLoadFailed,
                  icon: Icons.error_outline,
                ),
              ],
            ),
          );
        }
        return EditOwnProfile(
          profile: widget.profile,
          description: snapshot.data?.description ?? '',
        );
      },
    );
  }
}
