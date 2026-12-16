import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/user_profile_service.dart';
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
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(AppLocalizations.of(context)!.profileLoadFailed),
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
