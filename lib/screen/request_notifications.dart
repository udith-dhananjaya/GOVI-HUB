import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/purchase_request_service.dart';
import 'request_widgets.dart';

class RequestNotifications extends StatefulWidget {
  const RequestNotifications({super.key, required this.farmer});

  final bool farmer;

  @override
  State<RequestNotifications> createState() => _RequestNotificationsState();
}

class _RequestNotificationsState extends State<RequestNotifications> {
  final _service = PurchaseRequestService.instance;
  late final _events = _service.watchNotifications();

  Future<void> _read(RequestNotification event, {required bool open}) async {
    final l10n = AppLocalizations.of(context)!;
    if (open) {
      if (ModalRoute.of(context)?.isCurrent != true) return;
      Navigator.pushNamed(
        context,
        widget.farmer
            ? AppRoutes.farmerRequestDetails
            : AppRoutes.requestDetails,
        arguments: event.requestId,
      );
    }
    if (event.read) return;
    try {
      await _service.markRead(event.id);
    } catch (_) {
      if (mounted && !open) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.authFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(title: Text(l10n.notifications)),
      body: StreamBuilder<List<RequestNotification>>(
        stream: _events,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text(l10n.authFailed));
          final events = snapshot.data;
          if (events == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (events.isEmpty) return Center(child: Text(l10n.noNotifications));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              final timestamp = event.createdAt;
              return Card(
                child: ListTile(
                  leading: Icon(
                    event.read
                        ? Icons.notifications_none
                        : Icons.notifications_active_outlined,
                  ),
                  title: Text(
                    event.productName,
                    style: TextStyle(
                      fontWeight: event.read
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    [
                      requestStatusLabel(l10n, event.status),
                      if (!event.read) l10n.unread,
                      if (timestamp != null)
                        MaterialLocalizations.of(context)
                            .formatCompactDate(timestamp),
                    ].join(' · '),
                  ),
                  trailing: event.read
                      ? null
                      : IconButton(
                          tooltip: l10n.markRead,
                          onPressed: () => _read(event, open: false),
                          icon: const Icon(Icons.done),
                        ),
                  onTap: () => _read(event, open: true),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
