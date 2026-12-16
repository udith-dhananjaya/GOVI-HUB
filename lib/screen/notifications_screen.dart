import 'package:material_ui/material_ui.dart';

import 'request_notifications.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const RequestNotifications(farmer: true);
}
