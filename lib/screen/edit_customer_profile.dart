import 'package:material_ui/material_ui.dart';

import '../services/user_profile_service.dart';
import 'profile_widgets.dart';

class EditCustomerProfileScreen extends StatelessWidget {
  const EditCustomerProfileScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) => EditOwnProfile(profile: profile);
}
