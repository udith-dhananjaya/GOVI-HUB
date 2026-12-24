import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../services/purchase_request_service.dart';
import '../services/trust_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/govihub_ui.dart';
import 'product_widgets.dart';
import 'request_widgets.dart';

class RateFarmerScreen extends StatefulWidget {
  const RateFarmerScreen({
    super.key,
    required this.request,
    this.service,
    this.profiles,
  });

  final PurchaseRequest request;
  final TrustService? service;
  final Stream<FarmerPublicProfile?>? profiles;

  @override
  State<RateFarmerScreen> createState() => _RateFarmerScreenState();
}

class _RateFarmerScreenState extends State<RateFarmerScreen> {
  final _comment = TextEditingController();
  late final _service = widget.service ?? TrustService.instance;
  int _rating = 0;
  bool _busy = false;

  bool get _eligible =>
      widget.request.status == RequestStatus.completed &&
      widget.request.customerUid != widget.request.farmerUid &&
      _service.currentUid == widget.request.customerUid;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _rating == 0 || !_eligible) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final created = await _service.review(
        widget.request,
        _rating,
        _comment.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(created ? l10n.reviewSaved : l10n.reviewExists)),
      );
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.authFailed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [
      l10n.ratingVeryPoor,
      l10n.ratingPoor,
      l10n.ratingFair,
      l10n.ratingGood,
      l10n.ratingExcellent,
    ];
    return PopScope(
      canPop: !_busy,
      child: GoviHubScaffold(
        title: l10n.rateFarmer,
        body: GoviHubScroll(
          children: [
            if (!_eligible)
              GoviHubNotice(l10n.reviewUnavailable, icon: Icons.star_border)
            else ...[
              GoviHubCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    GoviHubHeading(widget.request.productName),
                    ProductFarmerName(
                      farmerUid: widget.request.farmerUid,
                      showDistrict: true,
                      profiles: widget.profiles,
                    ),
                    const RequestStatusBadge(RequestStatus.completed),
                    Text(l10n.ratingPrompt),
                    Wrap(
                      children: [
                        for (var value = 1; value <= 5; value++)
                          Semantics(
                            selected: _rating == value,
                            child: IconButton(
                              tooltip: labels[value - 1],
                              onPressed: _busy
                                  ? null
                                  : () => setState(() => _rating = value),
                              icon: Icon(
                                value <= _rating
                                    ? Icons.star
                                    : Icons.star_border,
                                color: context.warningColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (_rating > 0) Text(labels[_rating - 1]),
                    TextField(
                      controller: _comment,
                      enabled: !_busy,
                      maxLength: 500,
                      maxLines: 4,
                      decoration: goviField(
                        context,
                        l10n.writeReview,
                        icon: Icons.edit_note,
                      ),
                    ),
                  ],
                ),
              ),
              GoviHubButton(
                label: l10n.submit,
                icon: Icons.star_outline,
                busy: _busy,
                onPressed: _rating == 0 ? null : _submit,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
