import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../routes/app_routes.dart';
import '../services/product_service.dart';
import '../services/purchase_request_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/govihub_ui.dart';
import 'marketplace_widgets.dart';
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

(IconData, Color) requestStatusStyle(
  BuildContext context,
  RequestStatus status,
) => switch (status) {
  RequestStatus.pending => (Icons.schedule, const Color(0xFF995208)),
  RequestStatus.accepted => (
    Icons.check_circle_outline,
    const Color(0xFF2E7D32),
  ),
  RequestStatus.rejected => (Icons.cancel_outlined, goviError),
  RequestStatus.completed => (Icons.task_alt, const Color(0xFF1565C0)),
  RequestStatus.cancelled => (Icons.remove_circle_outline, goviMuted),
};

String requestDetailsRoute(bool farmer) =>
    farmer ? AppRoutes.farmerRequestDetails : AppRoutes.requestDetails;

class RequestStatusBadge extends StatelessWidget {
  const RequestStatusBadge(this.status, {super.key});
  final RequestStatus status;
  @override
  Widget build(BuildContext context) {
    final (icon, color) = requestStatusStyle(context, status);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: .11),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(icon, color: color, size: 18),
              Flexible(
                child: Text(
                  requestStatusLabel(AppLocalizations.of(context)!, status),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RequestList extends StatefulWidget {
  const RequestList({
    super.key,
    required this.farmer,
    this.service,
    this.products,
    this.publicProfiles,
  });
  final bool farmer;
  final PurchaseRequestService? service;
  final ProductService? products;
  final UserProfileService? publicProfiles;
  @override
  State<RequestList> createState() => _RequestListState();
}

class _RequestListState extends State<RequestList> {
  late final _service = widget.service ?? PurchaseRequestService.instance;
  late final _requests = _service.watchMine(farmer: widget.farmer);
  RequestStatus? _filter;
  // Multiple requests can reference the same farmer.
  final _publicProfiles = <String, Future<FarmerPublicProfile?>>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubScaffold(
      title: widget.farmer ? l10n.manageRequestTitle : l10n.myRequests,
      body: StreamBuilder<List<PurchaseRequest>>(
        stream: _requests,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return GoviHubScroll(children: [GoviHubNotice(l10n.authFailed)]);
          }
          final requests = snapshot.data;
          if (requests == null) {
            return Center(child: CircularProgressIndicator(color: goviGreen));
          }
          final visible = requests
              .where((r) => _filter == null || r.status == _filter)
              .toList();
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: 1 + (visible.isEmpty ? 1 : visible.length),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      GoviHubHeading(l10n.requestCountText(requests.length)),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          spacing: 8,
                          children: [
                            for (final status in [
                              null,
                              ...RequestStatus.values,
                            ])
                              ChoiceChip(
                                label: Text(
                                  status == null
                                      ? l10n.allItems
                                      : requestStatusLabel(l10n, status),
                                ),
                                selected: status == _filter,
                                selectedColor: goviLight,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                                onSelected: (_) =>
                                    setState(() => _filter = status),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }
              if (visible.isEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    GoviHubNotice(
                      requests.isEmpty
                          ? l10n.noRequests
                          : l10n.noFilteredRequests,
                      icon: Icons.shopping_basket_outlined,
                    ),
                    if (requests.isEmpty && !widget.farmer)
                      GoviHubButton(
                        label: l10n.browseProducts,
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.browseProducts,
                        ),
                      ),
                  ],
                );
              }
              final request = visible[index - 1];
              return Padding(
                key: ValueKey(request.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: GoviHubCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      _RequestSummary(
                        request: request,
                        products: widget.products,
                        compact: true,
                        farmerProfile: widget.farmer
                            ? null
                            : _publicProfiles.putIfAbsent(
                                request.farmerUid,
                                () =>
                                    (widget.publicProfiles ??
                                            UserProfileService.instance)
                                        .watchFarmer(request.farmerUid)
                                        .first,
                              ),
                      ),
                      GoviHubButton(
                        label: l10n.viewDetails,
                        secondary: true,
                        icon: Icons.chevron_right,
                        onPressed: () => Navigator.pushNamed(
                          context,
                          requestDetailsRoute(widget.farmer),
                          arguments: request.id,
                        ),
                      ),
                    ],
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

class _RequestSummary extends StatelessWidget {
  const _RequestSummary({
    required this.request,
    this.products,
    this.compact = false,
    this.farmerProfile,
  });
  final PurchaseRequest request;
  final ProductService? products;
  final bool compact;
  final Future<FarmerPublicProfile?>? farmerProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final photo = LinkedProductImage(
      key: ValueKey(request.productId),
      productId: request.productId,
      height: compact ? 72 : 180,
      service: products,
      showCaptureInfo: !compact,
      showCategory: !compact,
    );
    final amount = NumberFormat(
      '#,##0.###',
      l10n.localeName,
    ).format(request.quantityMilli / 1000);
    final unit = marketplaceUnit(l10n, request.unit);
    final information = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        GoviHubHeading(request.productName),
        if (farmerProfile != null)
          FutureBuilder<FarmerPublicProfile?>(
            future: farmerProfile,
            builder: (context, snapshot) {
              final name = snapshot.data?.name.trim();
              return name == null || name.isEmpty
                  ? const SizedBox.shrink()
                  : Text(name);
            },
          ),
        RequestStatusBadge(request.status),
        Text('${l10n.quantity}: $amount $unit'),
        Text('${marketplaceMoney(l10n, request.priceCents)} / $unit'),
        Text(
          '${l10n.estimatedTotal}: ${marketplaceMoney(l10n, request.totalCents)}',
          style: TextStyle(
            color: goviDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (request.createdAt case final date?)
          Text(
            '${l10n.requestDate}: ${DateFormat.yMMMd(l10n.localeName).format(date.toLocal())}',
            style: TextStyle(color: goviMuted, fontSize: 15),
          ),
      ],
    );
    return compact
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              SizedBox(width: 72, child: photo),
              Expanded(child: information),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [photo, information],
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
