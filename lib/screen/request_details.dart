import 'package:material_ui/material_ui.dart';

import 'request_widgets.dart';

class RequestDetailsScreen extends StatelessWidget {
  const RequestDetailsScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) =>
      LiveRequestDetails(id: requestId, farmer: false);
}
