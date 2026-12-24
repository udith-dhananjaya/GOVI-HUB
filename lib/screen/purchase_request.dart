import 'package:material_ui/material_ui.dart';

import '../widgets/govihub_theme.dart';

import '../l10n/app_localizations.dart';
import '../widgets/govihub_ui.dart';
import '../services/product_service.dart';
import '../services/purchase_request_service.dart';
import 'marketplace_widgets.dart';
import 'product_widgets.dart';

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
  late final _service = PurchaseRequestService.instance;
  late final _requestId = _service.newId();
  bool _sending = false;

  @override
  void dispose() {
    _quantity.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending ||
        !widget.product.inStock ||
        !_form.currentState!.validate()) {
      return;
    }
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

  bool _isValidQuantity(int quantity) {
    final product = widget.product;
    return quantity > 0 &&
        quantity <= product.quantityMilli &&
        (product.unit != ProductUnit.piece || quantity % 1000 == 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final product = widget.product;
    final quantity = parseDecimal(_quantity.text, 3);
    return PopScope(
      canPop: !_sending,
      child: GoviHubScaffold(
        title: l10n.purchaseRequests,
        body: Form(
          key: _form,
          child: GoviHubScroll(
            children: [
              GoviHubCard(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    ProductImage(product: product, height: 164),
                    GoviHubHeading(product.name, large: true),
                    Text(
                      marketplacePrice(l10n, product),
                      style: TextStyle(
                        color: context.headingColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 24,
                      ),
                    ),
                    ProductDetailLine(
                      icon: Icons.scale_outlined,
                      text:
                          '${l10n.quantity}: ${marketplaceQuantity(l10n, product)}',
                    ),
                    ProductAvailabilityBadge(product: product),
                  ],
                ),
              ),
              GoviHubCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 13,
                  children: [
                    GoviHubHeading(l10n.purchaseRequests),
                    TextFormField(
                      controller: _quantity,
                      enabled: !_sending && product.inStock,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: goviField(
                        context,
                        '${l10n.quantity} (${marketplaceUnit(l10n, product.unit)})',
                        icon: Icons.scale_outlined,
                        required: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        final amount = parseDecimal(value ?? '', 3);
                        return amount != null && _isValidQuantity(amount)
                            ? null
                            : l10n.validQuantity;
                      },
                    ),
                    TextFormField(
                      controller: _message,
                      enabled: !_sending && product.inStock,
                      decoration: goviField(
                        context,
                        l10n.purchaseMessage,
                        icon: Icons.notes_outlined,
                      ),
                      maxLength: 500,
                      maxLines: 3,
                    ),
                    if (quantity != null && _isValidQuantity(quantity))
                      Text(
                        '${l10n.estimatedTotal}: ${marketplaceMoney(l10n, estimateTotal(product.priceCents, quantity))}',
                        style: TextStyle(
                          color: context.headingColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
              ),
              GoviHubButton(
                label: l10n.sendRequest,
                icon: Icons.send_outlined,
                busy: _sending,
                onPressed: product.inStock ? _send : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
