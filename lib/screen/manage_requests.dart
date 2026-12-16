import 'package:material_ui/material_ui.dart';

import 'request_widgets.dart';

class ManageRequestsScreen extends StatelessWidget {
  const ManageRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) => const RequestList(farmer: true);
}
