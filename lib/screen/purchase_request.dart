import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/product_service.dart';
import '../services/purchase_request_service.dart';

class PurchaseRequestScreen extends StatefulWidget {
  const PurchaseRequestScreen({super.key, required this.product});

  final Product product;

  @override
  State<PurchaseRequestScreen> createState() => _PurchaseRequestScreenState();
}

class _PurchaseRequestScreenState extends State<PurchaseRequestScreen> {
  final _form = GlobalKey<FormState>();
  final _message = TextEditingController();
  final _quantity = TextEditingController();
  final _service = PurchaseRequestService.instance;
  late final _requestId = _service.newId();
  bool _sending = false;

  @override
  void dispose() {
    _quantity.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _sending = true);
    try {
      await _service.submit(
        _requestId,
        widget.product,
        parseDecimal(_quantity.text, 3)!,
        _message.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.requestSent)));
      Navigator.pop(context);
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
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final product = widget.product;
    final quantity = parseDecimal(_quantity.text, 3);
    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8F3),
        appBar: AppBar(
          title: Text(l10n.purchaseRequests),
          foregroundColor: const Color(0xFF247A3D),
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                product.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('${product.priceText} · ${product.quantityText}'),
              const SizedBox(height: 20),
              TextFormField(
                controller: _quantity,
                enabled: !_sending,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${l10n.quantity} (${product.unit.name})',
                ),
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  final amount = parseDecimal(value ?? '', 3);
                  return amount == null ||
                          amount <= 0 ||
                          amount > product.quantityMilli ||
                          (product.unit == ProductUnit.piece &&
                              amount % 1000 != 0)
                      ? l10n.validQuantity
                      : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _message,
                enabled: !_sending,
                decoration: InputDecoration(labelText: l10n.description),
                maxLength: 500,
                maxLines: 3,
              ),
              if (quantity != null)
                Text(
                  '${l10n.estimatedTotal} Rs. ${decimalText(estimateTotal(product.priceCents, quantity), 2)}',
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _sending ? null : _send,
                child: _sending
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.submit),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
