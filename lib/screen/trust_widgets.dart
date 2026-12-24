import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../services/trust_service.dart';
import '../widgets/govihub_ui.dart';

class FarmerReviews extends StatefulWidget {
  const FarmerReviews({
    super.key,
    required this.farmerUid,
    this.showEntries = true,
    this.reviews,
  });

  final String farmerUid;
  final bool showEntries;
  final Stream<List<FarmerReview>>? reviews;

  @override
  State<FarmerReviews> createState() => _FarmerReviewsState();
}

class _FarmerReviewsState extends State<FarmerReviews> {
  late final _reviews =
      widget.reviews ?? TrustService.instance.watchReviews(widget.farmerUid);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<List<FarmerReview>>(
      stream: _reviews,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return GoviHubNotice(l10n.authFailed, icon: Icons.error_outline);
        }
        final reviews = snapshot.data;
        if (reviews == null) return const LinearProgressIndicator();
        if (reviews.isEmpty) {
          return GoviHubNotice(l10n.noReviews, icon: Icons.star_border);
        }
        final average =
            reviews.fold<int>(0, (sum, review) => sum + review.rating) /
            reviews.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            GoviHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  GoviHubHeading('${average.toStringAsFixed(1)} / 5'),
                  ExcludeSemantics(
                    child: Wrap(
                      children: [
                        for (var value = 1; value <= 5; value++)
                          Icon(
                            average >= value
                                ? Icons.star
                                : average >= value - .5
                                ? Icons.star_half
                                : Icons.star_outline,
                            color: context.warningColor,
                          ),
                      ],
                    ),
                  ),
                  Text('${l10n.reviews} (${reviews.length})'),
                  if (widget.showEntries)
                    for (var value = 5; value >= 1; value--)
                      Builder(
                        builder: (context) {
                          final count = reviews
                              .where((review) => review.rating == value)
                              .length;
                          return Row(
                            spacing: 8,
                            children: [
                              Flexible(child: Text(l10n.starsLabelText(value))),
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: count / reviews.length,
                                ),
                              ),
                              Text('$count'),
                            ],
                          );
                        },
                      ),
                ],
              ),
            ),
            if (widget.showEntries)
              for (final review in reviews)
                GoviHubCard(
                  padding: EdgeInsets.zero,
                  child: ExpansionTile(
                    enabled: review.comment.trim().isNotEmpty,
                    leading: CircleAvatar(
                      backgroundColor: context.selectedColor,
                      child: Icon(
                        Icons.person_outline,
                        color: context.accentColor,
                      ),
                    ),
                    title: Text(l10n.starsLabelText(review.rating)),
                    subtitle: review.createdAt == null
                        ? null
                        : Text(
                            MaterialLocalizations.of(context)
                                .formatMediumDate(review.createdAt!.toLocal()),
                          ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(review.comment),
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }
}

class ReportButton extends StatelessWidget {
  const ReportButton({
    super.key,
    required this.targetType,
    required this.targetId,
  });

  final String targetType;
  final String targetId;

  Future<void> _report(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final submitted = await showDialog<bool>(
      context: context,
      builder: (_) => _ReportDialog(targetType: targetType, targetId: targetId),
    );
    if (submitted == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.reportSent)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TextButton.icon(
      onPressed: () => _report(context),
      icon: const Icon(Icons.flag_outlined),
      label: Text(
        targetType == 'product' ? l10n.reportProduct : l10n.reportUser,
      ),
    );
  }
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog({required this.targetType, required this.targetId});

  final String targetType;
  final String targetId;

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _reason = TextEditingController();
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || _reason.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await TrustService.instance.report(
        widget.targetType,
        widget.targetId,
        _reason.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(
          widget.targetType == 'product' ? l10n.reportProduct : l10n.reportUser,
        ),
        content: TextField(
          controller: _reason,
          enabled: !_busy,
          maxLength: 500,
          maxLines: 4,
          onChanged: (_) => setState(() {}),
          decoration: goviField(
            context,
            l10n.reportReason,
            icon: Icons.flag_outlined,
          ).copyWith(errorText: _failed ? l10n.authFailed : null),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: _busy || _reason.text.trim().isEmpty ? null : _send,
            child: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.submitReport),
          ),
        ],
      ),
    );
  }
}
