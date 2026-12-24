import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../services/purchase_request_service.dart';
import '../widgets/govihub_ui.dart';
import 'request_widgets.dart';

class RequestNotifications extends StatefulWidget {
  const RequestNotifications({super.key, required this.farmer, this.service});

  final bool farmer;
  final PurchaseRequestService? service;

  @override
  State<RequestNotifications> createState() => _RequestNotificationsState();
}

class _RequestNotificationsState extends State<RequestNotifications> {
  late final _service = widget.service ?? PurchaseRequestService.instance;
  late final _events = _service.watchNotifications();
  final _marking = <String>{};
  bool _unreadOnly = false;

  Future<void> _read(RequestNotification event, {required bool open}) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (open) {
      if (ModalRoute.of(context)?.isCurrent != true) return;
      Navigator.pushNamed(
        context,
        requestDetailsRoute(widget.farmer),
        arguments: event.requestId,
      );
    }
    if (event.read || !_marking.add(event.id)) return;
    setState(() {});
    try {
      await _service.markRead(event.id);
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.authFailed)));
      }
    } finally {
      _marking.remove(event.id);
      if (mounted) setState(() {});
    }
  }

  String _group(AppLocalizations l10n, DateTime? time, DateTime now) {
    if (DateUtils.isSameDay(time, now)) return l10n.todayGroup;
    if (DateUtils.isSameDay(time, DateTime(now.year, now.month, now.day - 1))) {
      return l10n.yesterdayGroup;
    }
    return l10n.earlierGroup;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    return GoviHubScaffold(
      title: l10n.notifications,
      body: StreamBuilder<List<RequestNotification>>(
        stream: _events,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return GoviHubScroll(
              children: [
                GoviHubNotice(l10n.authFailed, icon: Icons.error_outline),
              ],
            );
          }
          final events = snapshot.data;
          if (events == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final visible = events
              .where((event) => !_unreadOnly || !event.read)
              .toList();
          final now = DateTime.now();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final unread in [false, true])
                      ChoiceChip(
                        label: Text(unread ? l10n.unread : l10n.allItems),
                        selected: _unreadOnly == unread,
                        onSelected: (_) => setState(() => _unreadOnly = unread),
                      ),
                  ],
                ),
              ),
              if (visible.isEmpty)
                Expanded(
                  child: GoviHubScroll(
                    children: [
                      GoviHubNotice(
                        events.isEmpty ? l10n.noNotifications : l10n.noUnread,
                        icon: Icons.notifications_none,
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final event = visible[index];
                      final time = event.createdAt?.toLocal();
                      final group = _group(l10n, time, now);
                      final startsGroup =
                          index == 0 ||
                          group !=
                              _group(
                                l10n,
                                visible[index - 1].createdAt?.toLocal(),
                                now,
                              );
                      final (icon, color) = requestStatusStyle(
                        context,
                        event.status,
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (startsGroup)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: GoviHubHeading(group),
                              ),
                            GoviHubCard(
                              padding: EdgeInsets.zero,
                              child: ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                tileColor: event.read
                                    ? null
                                    : context.selectedColor,
                                leading: Icon(icon, color: color),
                                title: Text(
                                  event.productName,
                                  style: TextStyle(
                                    fontWeight: event.read
                                        ? FontWeight.normal
                                        : FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RequestStatusBadge(event.status),
                                    if (time != null)
                                      Text(dates.formatMediumDate(time)),
                                    if (!event.read) Text(l10n.unread),
                                  ],
                                ),
                                trailing: event.read
                                    ? null
                                    : IconButton(
                                        tooltip: l10n.markRead,
                                        onPressed: _marking.contains(event.id)
                                            ? null
                                            : () => _read(event, open: false),
                                        icon: const Icon(Icons.done),
                                      ),
                                onTap: () => _read(event, open: true),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
