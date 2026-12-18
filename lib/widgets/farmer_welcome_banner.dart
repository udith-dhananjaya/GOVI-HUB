import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class FarmerWelcomeBanner extends StatelessWidget {
  const FarmerWelcomeBanner({
    super.key,
    required this.greeting,
    required this.description,
  });

  final String greeting;
  final String description;

  @override
  Widget build(BuildContext context) => DashboardWelcomeBanner(
    greeting: greeting,
    description: description,
    illustration: const _FarmerPortrait(),
  );
}

class DashboardWelcomeBanner extends StatelessWidget {
  const DashboardWelcomeBanner({
    super.key,
    required this.greeting,
    required this.description,
    required this.illustration,
  });

  final String greeting;
  final String description;
  final CustomPainter illustration;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final largeText = MediaQuery.textScalerOf(context).scale(20) > 27;
      final artWidth = math.min(
        145.0,
        constraints.maxWidth * (largeText ? .28 : .34),
      );
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF215A38), Color(0xFF397643), Color(0xFF618D48)],
            ),
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: artWidth + 20,
                child: IgnorePointer(child: CustomPaint(painter: illustration)),
              ),
              SizedBox(
                width: constraints.maxWidth,
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(16, 13, artWidth, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: Color(0xFFEAF5E6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class GoviHubLeafMark extends StatelessWidget {
  const GoviHubLeafMark({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 38,
    height: 36,
    child: CustomPaint(painter: _LeafMark()),
  );
}

class _LeafMark extends CustomPainter {
  const _LeafMark();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 38, size.height / 36);
    final paint = Paint()..color = const Color(0xFF4E944A);
    canvas.drawPath(
      Path()
        ..moveTo(19, 28)
        ..cubicTo(10, 13, 23, 6, 37, 4)
        ..cubicTo(31, 9, 33, 25, 19, 28)
        ..close(),
      paint,
    );
    paint.color = const Color(0xFF76A95D);
    canvas.drawPath(
      Path()
        ..moveTo(16, 29)
        ..cubicTo(8, 31, 7, 22, 0, 19)
        ..cubicTo(9, 15, 16, 19, 16, 29)
        ..close(),
      paint,
    );
    paint
      ..color = const Color(0xFFF2F8E8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(
      Path()
        ..moveTo(18, 30)
        ..quadraticBezierTo(20, 18, 30, 10),
      paint,
    );
  }

  @override
  bool shouldRepaint(_LeafMark oldDelegate) => false;
}

// Drawn locally so the portrait needs neither a network request nor an asset.
class _FarmerPortrait extends CustomPainter {
  const _FarmerPortrait();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 151, size.height / 118);
    canvas.translate(size.width - 151 * scale, size.height - 118 * scale);
    canvas.scale(scale, scale);
    final paint = Paint();
    void fill(Path path, int color) {
      canvas.drawPath(
        path,
        paint
          ..color = Color(color)
          ..style = PaintingStyle.fill,
      );
    }

    void oval(double x, double y, double w, double h, int color) {
      canvas.drawOval(
        Rect.fromLTWH(x, y, w, h),
        paint
          ..color = Color(color)
          ..style = PaintingStyle.fill,
      );
    }

    void line(Path path, int color, double width) {
      canvas.drawPath(
        path,
        paint
          ..color = Color(color)
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    fill(
      Path()
        ..moveTo(0, 108)
        ..quadraticBezierTo(32, 92, 52, 97)
        ..quadraticBezierTo(76, 91, 98, 68)
        ..quadraticBezierTo(129, 42, 151, 54)
        ..lineTo(151, 118)
        ..lineTo(0, 118)
        ..close(),
      0xFF7EA450,
    );
    fill(
      Path()
        ..moveTo(0, 117)
        ..quadraticBezierTo(33, 106, 70, 104)
        ..quadraticBezierTo(110, 96, 151, 72)
        ..lineTo(151, 118)
        ..close(),
      0xFF598F48,
    );
    line(
      Path()
        ..moveTo(14, 115)
        ..quadraticBezierTo(78, 102, 151, 92),
      0xFF95B862,
      2,
    );
    line(
      Path()
        ..moveTo(26, 118)
        ..quadraticBezierTo(102, 109, 151, 102),
      0xFF95B862,
      2,
    );
    fill(
      Path()
        ..moveTo(13, 101)
        ..quadraticBezierTo(28, 102, 38, 92)
        ..quadraticBezierTo(34, 112, 13, 101)
        ..close(),
      0xFFB2D283,
    );

    // Straw brim, light cotton shirt, then face and expression.
    oval(45, 29, 93, 30, 0xFF7E4E18);
    fill(
      Path()
        ..moveTo(52, 118)
        ..quadraticBezierTo(54, 101, 69, 93)
        ..lineTo(82, 88)
        ..lineTo(99, 87)
        ..lineTo(116, 93)
        ..quadraticBezierTo(132, 98, 135, 118)
        ..close(),
      0xFFE9D3A6,
    );
    fill(
      Path()
        ..moveTo(99, 87)
        ..lineTo(116, 93)
        ..quadraticBezierTo(132, 98, 135, 118)
        ..lineTo(115, 118)
        ..quadraticBezierTo(116, 106, 99, 87)
        ..close(),
      0xFFD4B688,
    );
    fill(
      Path()
        ..moveTo(80, 72)
        ..lineTo(102, 72)
        ..lineTo(102, 92)
        ..quadraticBezierTo(91, 107, 80, 92)
        ..close(),
      0xFFAB653A,
    );
    oval(69, 51, 10, 18, 0xFFB86D40);
    oval(105, 51, 10, 18, 0xFFC47C4A);
    oval(74, 35, 36, 52, 0xFFD7935D);
    fill(
      Path()
        ..moveTo(74, 57)
        ..quadraticBezierTo(70, 46, 79, 39)
        ..quadraticBezierTo(95, 30, 107, 39)
        ..quadraticBezierTo(112, 42, 110, 57)
        ..lineTo(105, 47)
        ..quadraticBezierTo(91, 42, 78, 48)
        ..lineTo(77, 59)
        ..close(),
      0xFF3A291C,
    );
    oval(47, 26, 90, 27, 0xFFC98E37);
    fill(
      Path()
        ..moveTo(65, 35)
        ..quadraticBezierTo(67, 11, 83, 8)
        ..quadraticBezierTo(106, 2, 115, 22)
        ..lineTo(119, 35)
        ..quadraticBezierTo(94, 43, 65, 35)
        ..close(),
      0xFFF0C570,
    );
    line(
      Path()
        ..moveTo(69, 31)
        ..quadraticBezierTo(93, 37, 115, 30),
      0xFFA96B29,
      4,
    );
    line(
      Path()
        ..moveTo(52, 37)
        ..quadraticBezierTo(89, 54, 131, 37),
      0xFFE8B962,
      1.5,
    );
    line(
      Path()
        ..moveTo(77, 19)
        ..quadraticBezierTo(91, 9, 105, 16),
      0xFFF9D88C,
      2,
    );
    line(
      Path()
        ..moveTo(80, 56)
        ..quadraticBezierTo(84, 53, 87, 56),
      0xFF69422A,
      1.7,
    );
    line(
      Path()
        ..moveTo(97, 56)
        ..quadraticBezierTo(101, 53, 104, 56),
      0xFF69422A,
      1.7,
    );
    oval(83, 57, 3, 3, 0xFF3E271B);
    oval(99, 57, 3, 3, 0xFF3E271B);
    line(
      Path()
        ..moveTo(92, 58)
        ..quadraticBezierTo(89, 65, 93, 66),
      0xFFAE6A42,
      1.8,
    );
    fill(
      Path()
        ..moveTo(82, 72)
        ..quadraticBezierTo(85, 65, 92, 68)
        ..quadraticBezierTo(99, 65, 103, 72)
        ..quadraticBezierTo(94, 74, 92, 71)
        ..quadraticBezierTo(88, 74, 82, 72)
        ..close(),
      0xFF49301F,
    );
    line(
      Path()
        ..moveTo(87, 76)
        ..quadraticBezierTo(93, 80, 99, 75),
      0xFFFADEB5,
      2,
    );
    fill(
      Path()
        ..moveTo(79, 88)
        ..lineTo(92, 101)
        ..lineTo(82, 109)
        ..lineTo(72, 94)
        ..close(),
      0xFFF4E1BC,
    );
    fill(
      Path()
        ..moveTo(102, 88)
        ..lineTo(92, 101)
        ..lineTo(104, 107)
        ..lineTo(111, 94)
        ..close(),
      0xFFF4E1BC,
    );
    line(
      Path()
        ..moveTo(92, 103)
        ..lineTo(93, 118),
      0xFFC7A779,
      1.5,
    );
  }

  @override
  bool shouldRepaint(_FarmerPortrait oldDelegate) => false;
}
