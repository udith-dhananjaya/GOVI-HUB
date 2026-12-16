import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/product_service.dart';
import '../services/purchase_request_service.dart';
import 'product_widgets.dart';
import 'trust_widgets.dart';

String requestStatusLabel(AppLocalizations l10n, RequestStatus status) =>
    switch (status) {
      RequestStatus.pending => l10n.pending,
      RequestStatus.accepted => l10n.accepted,
      RequestStatus.rejected => l10n.rejected,
      RequestStatus.cancelled => l10n.cancelled,
      RequestStatus.completed => l10n.completed,
    };

class RequestList extends StatefulWidget {
  const RequestList({super.key, required this.farmer});

  final bool farmer;

  @override
  State<RequestList> createState() => _RequestListState();
}

class _RequestListState extends State<RequestList> {
  late final _requests = PurchaseRequestService.instance.watchMine(
    farmer: widget.farmer,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(
        title: Text(widget.farmer ? l10n.purchaseRequests : l10n.myRequests),
        foregroundColor: const Color(0xFF247A3D),
      ),
      body: StreamBuilder<List<PurchaseRequest>>(
        stream: _requests,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text(l10n.authFailed));
          final requests = snapshot.data;
          if (requests == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (requests.isEmpty) return Center(child: Text(l10n.noRequests));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.shopping_basket_outlined),
                  title: Text(request.productName),
                  subtitle: Text(
                    '${decimalText(request.quantityMilli, 3)} ${request.unit.name} · ${requestStatusLabel(l10n, request.status)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(
                    context,
                    widget.farmer
                        ? AppRoutes.farmerRequestDetails
                        : AppRoutes.requestDetails,
                    arguments: request.id,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class LiveRequestDetails extends StatefulWidget {
  const LiveRequestDetails({super.key, required this.id, required this.farmer});

  final String id;
  final bool farmer;

  @override
  State<LiveRequestDetails> createState() => _LiveRequestDetailsState();
}

class _LiveRequestDetailsState extends State<LiveRequestDetails> {
  final _service = PurchaseRequestService.instance;
  late final _request = _service.watch(widget.id);
  bool _busy = false;

  Future<void> _change(RequestStatus target) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await _service.transition(widget.id, target);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is StateError ? l10n.quantityChanged : l10n.authFailed,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F3),
      appBar: AppBar(
        title: Text(l10n.viewDetails),
        foregroundColor: const Color(0xFF247A3D),
      ),
      body: StreamBuilder<PurchaseRequest?>(
        stream: _request,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text(l10n.authFailed));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final request = snapshot.data;
          if (request == null) return Center(child: Text(l10n.noRequests));
          final createdAt = request.createdAt;
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                request.productName,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              LinkedProductImage(
                key: ValueKey(request.productId),
                productId: request.productId,
                height: 180,
                showCaptureInfo: true,
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: Text(l10n.status),
                      trailing: Text(requestStatusLabel(l10n, request.status)),
                    ),
                    ListTile(
                      title: Text(l10n.quantity),
                      trailing: Text(
                        '${decimalText(request.quantityMilli, 3)} ${request.unit.name}',
                      ),
                    ),
                    ListTile(
                      title: Text(l10n.estimatedTotal),
                      trailing: Text(
                        'Rs. ${decimalText(request.totalCents, 2)}',
                      ),
                    ),
                    if (createdAt != null)
                      ListTile(
                        title: Text(l10n.requestDate),
                        trailing: Text(
                          MaterialLocalizations.of(context)
                              .formatCompactDate(createdAt),
                        ),
                      ),
                    if (request.message.isNotEmpty)
                      ListTile(title: Text(request.message)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (_busy) const LinearProgressIndicator(),
              if (widget.farmer && request.status == RequestStatus.pending) ...[
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () => _change(RequestStatus.accepted),
                  child: Text(l10n.acceptRequest),
                ),
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _change(RequestStatus.rejected),
                  child: Text(l10n.rejectRequest),
                ),
              ],
              if (widget.farmer && request.status == RequestStatus.accepted)
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () => _change(RequestStatus.completed),
                  child: Text(l10n.markCompleted),
                ),
              if (!widget.farmer && request.status == RequestStatus.pending)
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _change(RequestStatus.cancelled),
                  child: Text(l10n.cancelRequest),
                ),
              ReportButton(
                targetType: 'user',
                targetId: widget.farmer
                    ? request.customerUid
                    : request.farmerUid,
              ),
              if (!widget.farmer && request.status == RequestStatus.completed)
                FilledButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.rateFarmer,
                    arguments: request,
                  ),
                  child: Text(l10n.rateFarmer),
                ),
            ],
          );
        },
      ),
    );
  }
}
