import 'package:material_ui/material_ui.dart';

import 'profile_widgets.dart';

class FarmerProfileScreen extends StatelessWidget {
  const FarmerProfileScreen({super.key, required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) =>
      OwnProfile(farmer: true, onLogout: onLogout);
}
