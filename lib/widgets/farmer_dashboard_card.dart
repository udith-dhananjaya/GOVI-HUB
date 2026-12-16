import 'package:material_ui/material_ui.dart';

const farmerGreen = Color(0xFF247A3D);
const farmerDarkGreen = Color(0xFF185A2B);
const farmerLightGreen = Color(0xFFE8F5E9);
const farmerText = Color(0xFF202020);
const farmerSecondaryText = Color(0xFF667085);

class FarmerDashboardCard extends StatelessWidget {
  const FarmerDashboardCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  static const _radius = BorderRadius.all(Radius.circular(15));

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: Color(0x191B4223),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: _radius,
          side: BorderSide(color: Color(0xFFE3EBDE)),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

class FarmerSectionHeading extends StatelessWidget {
  const FarmerSectionHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      color: farmerText,
      fontSize: 19,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
  );
}
