import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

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
  RequestStatus.pending => (
    Icons.schedule,
    context.tone(const Color(0xFF995208), context.warningColor),
  ),
  RequestStatus.accepted => (Icons.check_circle_outline, context.successColor),
  RequestStatus.rejected => (Icons.cancel_outlined, context.dangerColor),
  RequestStatus.completed => (Icons.task_alt, context.infoColor),
  RequestStatus.cancelled => (Icons.remove_circle_outline, context.mutedColor),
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
            return Center(
              child: CircularProgressIndicator(color: context.accentColor),
            );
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
                                selectedColor: context.selectedColor,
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
                      RequestActions(
                        request: request,
                        farmer: widget.farmer,
                        service: _service,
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
            color: context.headingColor,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (request.createdAt case final date?)
          Text(
            '${l10n.requestDate}: ${DateFormat.yMMMd(l10n.localeName).format(date.toLocal())}',
            style: TextStyle(color: context.mutedColor, fontSize: 15),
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
  const LiveRequestDetails({
    super.key,
    required this.id,
    required this.farmer,
    this.service,
    this.products,
  });
  final String id;
  final bool farmer;
  final PurchaseRequestService? service;
  final ProductService? products;
  @override
  State<LiveRequestDetails> createState() => _LiveRequestDetailsState();
}

class _LiveRequestDetailsState extends State<LiveRequestDetails> {
  late final _service = widget.service ?? PurchaseRequestService.instance;
  late final _request = _service.watch(widget.id);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GoviHubScaffold(
      title: l10n.viewDetails,
      body: StreamBuilder(
        stream: _request,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return GoviHubScroll(children: [GoviHubNotice(l10n.authFailed)]);
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: context.accentColor),
            );
          }
          final request = snapshot.data;
          if (request == null) {
            return GoviHubScroll(children: [GoviHubNotice(l10n.noRequests)]);
          }
          return GoviHubScroll(
            children: [
              GoviHubCard(
                child: _RequestSummary(
                  request: request,
                  products: widget.products,
                ),
              ),
              GoviHubCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    GoviHubHeading(l10n.status),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.check_circle_outline,
                        color: context.accentColor,
                      ),
                      title: Text(l10n.requestSubmitted),
                    ),
                    if (request.status == RequestStatus.completed)
                      const RequestStatusBadge(RequestStatus.accepted),
                    RequestStatusBadge(request.status),
                    if (request.updatedAt case final date?)
                      Text(
                        '${l10n.updatedOn}: ${DateFormat.yMMMd(l10n.localeName).add_jm().format(date.toLocal())}',
                      ),
                  ],
                ),
              ),
              if (!widget.farmer)
                GoviHubCard(
                  child: ListTile(
                    leading: Icon(
                      Icons.agriculture,
                      color: context.accentColor,
                    ),
                    title: ProductFarmerName(
                      farmerUid: request.farmerUid,
                      showDistrict: true,
                    ),
                    subtitle: Text(l10n.farmerProfile),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.farmerDetails,
                      arguments: request.farmerUid,
                    ),
                  ),
                ),
              if (request.message.trim().isNotEmpty)
                GoviHubCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      GoviHubHeading(l10n.description),
                      Text(request.message),
                    ],
                  ),
                ),
              RequestActions(
                request: request,
                farmer: widget.farmer,
                service: _service,
              ),
              ReportButton(
                targetType: 'user',
                targetId: widget.farmer
                    ? request.customerUid
                    : request.farmerUid,
              ),
            ],
          );
        },
      ),
    );
  }
}

class RequestActions extends StatefulWidget {
  const RequestActions({
    super.key,
    required this.request,
    required this.farmer,
    required this.service,
  });
  final PurchaseRequest request;
  final bool farmer;
  final PurchaseRequestService service;
  @override
  State<RequestActions> createState() => _RequestActionsState();
}

class _RequestActionsState extends State<RequestActions> {
  bool _busy = false;

  Future<void> _change(RequestStatus target, String label) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final request = widget.request;
    setState(() => _busy = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: context.panelColor,
          surfaceTintColor: Colors.transparent,
          title: Text(label),
          content: Text(l10n.confirmRequestAction),
          actions: [
            GoviHubButton(
              label: l10n.cancel,
              secondary: true,
              onPressed: () => Navigator.pop(context, false),
            ),
            GoviHubButton(
              label: label,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      );
      if (confirmed != true ||
          !mounted ||
          request.id != widget.request.id ||
          request.status != widget.request.status) {
        return;
      }
      await widget.service.transition(request.id, target);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is StateError ? l10n.quantityChanged : l10n.authFailed,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final request = widget.request;
    final actions = switch ((widget.farmer, request.status)) {
      (true, RequestStatus.pending) => [
        (RequestStatus.accepted, l10n.acceptRequest),
        (RequestStatus.rejected, l10n.rejectRequest),
      ],
      (true, RequestStatus.accepted) => [
        (RequestStatus.completed, l10n.markCompleted),
      ],
      (false, RequestStatus.pending) => [
        (RequestStatus.cancelled, l10n.cancelRequest),
      ],
      _ => <(RequestStatus, String)>[],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (_busy) LinearProgressIndicator(color: context.accentColor),
        for (final (target, label) in actions)
          if (target == RequestStatus.rejected)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: context.dangerColor,
                minimumSize: const Size(48, 50),
                side: BorderSide(color: context.dangerColor),
              ),
              onPressed: _busy ? null : () => _change(target, label),
              child: Text(label),
            )
          else
            GoviHubButton(
              label: label,
              secondary: target == RequestStatus.cancelled,
              onPressed: _busy ? null : () => _change(target, label),
            ),
        if (!widget.farmer &&
            request.status == RequestStatus.completed &&
            request.customerUid != request.farmerUid &&
            request.customerUid == widget.service.uid)
          GoviHubButton(
            label: l10n.rateFarmer,
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.rateFarmer,
              arguments: request,
            ),
          ),
      ],
    );
  }
}
