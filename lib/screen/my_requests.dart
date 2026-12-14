import 'package:flutter/material.dart';

import 'request_widgets.dart';

class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) => const RequestList(farmer: false);
}
