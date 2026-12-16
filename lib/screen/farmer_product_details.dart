import 'package:material_ui/material_ui.dart';

import 'customer_product_details.dart';

class FarmerProductDetails extends StatelessWidget {
  const FarmerProductDetails({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) =>
      CustomerProductDetailsScreen(productId: productId, ownerView: true);
}
