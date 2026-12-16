import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/purchase_request_service.dart';
import '../services/trust_service.dart';

class RateFarmerScreen extends StatefulWidget {
  const RateFarmerScreen({super.key, required this.request});

  final PurchaseRequest request;

  @override
  State<RateFarmerScreen> createState() => _RateFarmerScreenState();
}

class _RateFarmerScreenState extends State<RateFarmerScreen> {
  final _comment = TextEditingController();
  int _rating = 0;
  bool _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _rating == 0) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final created = await TrustService.instance.review(
        widget.request,
        _rating,
        _comment.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(created ? l10n.save : l10n.reviewExists)),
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
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8F3),
        appBar: AppBar(title: Text(l10n.rateFarmer)),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.request.productName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Wrap(
              children: [
                for (var value = 1; value <= 5; value++)
                  IconButton(
                    tooltip: '$value / 5',
                    onPressed: _busy
                        ? null
                        : () => setState(() => _rating = value),
                    icon: Icon(
                      value <= _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                  ),
              ],
            ),
            TextField(
              controller: _comment,
              enabled: !_busy,
              maxLength: 500,
              maxLines: 4,
              decoration: InputDecoration(labelText: l10n.writeReview),
            ),
            FilledButton(
              onPressed: _busy || _rating == 0 ? null : _submit,
              child: Text(l10n.submit),
            ),
          ],
        ),
      ),
    );
  }
}
