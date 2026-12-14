import 'package:flutter/material.dart';

import 'request_notifications.dart';

class CustomerNotificationsScreen extends StatelessWidget {
  const CustomerNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const RequestNotifications(farmer: false);
}
