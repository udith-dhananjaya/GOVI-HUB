import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/trust_service.dart';

class FarmerReviews extends StatefulWidget {
  const FarmerReviews({
    super.key,
    required this.farmerUid,
    this.showEntries = true,
  });

  final String farmerUid;
  final bool showEntries;

  @override
  State<FarmerReviews> createState() => _FarmerReviewsState();
}

class _FarmerReviewsState extends State<FarmerReviews> {
  late final _reviews = TrustService.instance.watchReviews(widget.farmerUid);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<List<FarmerReview>>(
      stream: _reviews,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text(l10n.authFailed);
        final reviews = snapshot.data;
        if (reviews == null) return const LinearProgressIndicator();
        if (reviews.isEmpty) return Text(l10n.noReviews);
        final average =
            reviews.fold<int>(0, (sum, review) => sum + review.rating) /
            reviews.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: const Icon(Icons.star, color: Colors.amber),
              title: Text('${average.toStringAsFixed(1)} / 5'),
              subtitle: Text('${l10n.reviews} (${reviews.length})'),
            ),
            if (widget.showEntries)
              for (final review in reviews)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.star_outline),
                    title: Text('${review.rating} / 5'),
                    subtitle: review.comment.isEmpty
                        ? null
                        : Text(review.comment),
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
        title: Text(
          widget.targetType == 'product' ? l10n.reportProduct : l10n.reportUser,
        ),
        content: TextField(
          controller: _reason,
          enabled: !_busy,
          maxLength: 500,
          maxLines: 4,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.reportReason,
            errorText: _failed ? l10n.authFailed : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: _busy || _reason.text.trim().isEmpty ? null : _send,
            child: Text(l10n.submit),
          ),
        ],
      ),
    );
  }
}
