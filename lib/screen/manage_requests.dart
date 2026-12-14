import 'package:flutter/material.dart';

import 'request_widgets.dart';

class ManageRequestsScreen extends StatelessWidget {
  const ManageRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) => const RequestList(farmer: true);
}
