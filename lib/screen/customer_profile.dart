import 'package:material_ui/material_ui.dart';

import 'profile_widgets.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key, required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) =>
      OwnProfile(farmer: false, onLogout: onLogout);
}
