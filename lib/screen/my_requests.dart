import 'package:material_ui/material_ui.dart';

import 'request_widgets.dart';

class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) => const RequestList(farmer: false);
}
