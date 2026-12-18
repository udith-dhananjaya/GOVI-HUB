import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'farmer_welcome_banner.dart';

class CustomerWelcomeBanner extends StatelessWidget {
  const CustomerWelcomeBanner({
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
    illustration: const _CustomerPortrait(),
  );
}

// The shopper and basket are drawn locally in the same space as the farmer art.
class _CustomerPortrait extends CustomPainter {
  const _CustomerPortrait();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 151, size.height / 118);
    canvas.translate(size.width - 151 * scale, size.height - 118 * scale);
    canvas.scale(scale);
    final paint = Paint();

    void oval(double x, double y, double w, double h, int color) {
      canvas.drawOval(Rect.fromLTWH(x, y, w, h), paint..color = Color(color));
    }

    void fill(Path path, int color) {
      canvas.drawPath(path, paint..color = Color(color));
    }

    void stroke(Path path, int color, double width) {
      canvas.drawPath(
        path,
        paint
          ..color = Color(color)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width,
      );
      paint.style = PaintingStyle.fill;
    }

    fill(
      Path()
        ..moveTo(0, 118)
        ..quadraticBezierTo(29, 92, 65, 96)
        ..quadraticBezierTo(109, 46, 151, 67)
        ..lineTo(151, 118)
        ..close(),
      0xFF78A151,
    );
    fill(
      Path()
        ..moveTo(5, 118)
        ..quadraticBezierTo(41, 97, 87, 108)
        ..quadraticBezierTo(128, 79, 151, 86)
        ..lineTo(151, 118)
        ..close(),
      0xFF98B568,
    );
    stroke(
      Path()
        ..moveTo(29, 116)
        ..quadraticBezierTo(49, 109, 69, 113),
      0xFFC0CE8D,
      1.5,
    );

    // Hair, blouse and face.
    oval(100, 10, 22, 20, 0xFF29302C);
    fill(
      Path()
        ..moveTo(67, 37)
        ..cubicTo(62, 10, 99, 3, 111, 26)
        ..quadraticBezierTo(119, 49, 111, 67)
        ..lineTo(67, 60)
        ..close(),
      0xFF292D2C,
    );
    fill(
      Path()
        ..moveTo(84, 60)
        ..cubicTo(70, 63, 59, 72, 53, 93)
        ..lineTo(61, 118)
        ..lineTo(130, 118)
        ..quadraticBezierTo(130, 74, 105, 63)
        ..close(),
      0xFFE9B447,
    );
    fill(
      Path()
        ..moveTo(113, 68)
        ..quadraticBezierTo(105, 92, 77, 118)
        ..lineTo(107, 118)
        ..quadraticBezierTo(123, 99, 125, 81)
        ..close(),
      0xFFF2CE77,
    );
    oval(84, 48, 21, 26, 0xFFB36B45);
    oval(74, 23, 34, 39, 0xFFCA8659);
    oval(102, 38, 9, 12, 0xFFCA8659);
    fill(
      Path()
        ..moveTo(72, 40)
        ..quadraticBezierTo(86, 36, 98, 24)
        ..quadraticBezierTo(101, 34, 108, 38)
        ..quadraticBezierTo(104, 15, 88, 18)
        ..quadraticBezierTo(74, 18, 72, 40)
        ..close(),
      0xFF292D2C,
    );
    oval(82, 39, 3.2, 3.4, 0xFF352820);
    oval(96, 38, 3.2, 3.4, 0xFF352820);
    oval(105, 49, 4.5, 4.5, 0xFFFFDB81);
    stroke(
      Path()
        ..moveTo(86, 50)
        ..quadraticBezierTo(91, 55, 97, 49),
      0xFF683931,
      1.5,
    );

    // Basket handle and vegetables.
    stroke(
      Path()
        ..moveTo(61, 93)
        ..quadraticBezierTo(78, 62, 104, 93),
      0xFF815137,
      3,
    );
    oval(57, 81, 17, 15, 0xFFD74B38);
    oval(69, 86, 14, 12, 0xFFBC382A);
    fill(
      Path()
        ..moveTo(63, 82)
        ..lineTo(66, 78)
        ..lineTo(68, 82)
        ..lineTo(72, 81)
        ..lineTo(68, 85)
        ..close(),
      0xFF327048,
    );
    fill(
      Path()
        ..moveTo(82, 80)
        ..quadraticBezierTo(94, 76, 91, 87)
        ..lineTo(82, 96)
        ..lineTo(78, 92)
        ..close(),
      0xFFEE862E,
    );
    stroke(
      Path()
        ..moveTo(88, 81)
        ..lineTo(92, 74)
        ..moveTo(88, 80)
        ..lineTo(87, 73),
      0xFF357C4D,
      2,
    );
    oval(92, 79, 15, 16, 0xFF378352);
    oval(99, 83, 10, 13, 0xFF549D58);
    fill(
      Path()
        ..moveTo(54, 92)
        ..lineTo(109, 92)
        ..lineTo(103, 112)
        ..quadraticBezierTo(83, 121, 61, 112)
        ..close(),
      0xFFAF7947,
    );
    for (final y in [96.0, 101.0, 106.0, 111.0]) {
      stroke(
        Path()
          ..moveTo(58 + (y - 96) / 4, y)
          ..quadraticBezierTo(80, y + 5, 105 - (y - 96) / 4, y),
        0xFFD9AA6B,
        1.4,
      );
    }
    stroke(
      Path()
        ..moveTo(119, 93)
        ..quadraticBezierTo(118, 108, 105, 107),
      0xFFCA8659,
      9,
    );
    oval(53, 96, 10, 12, 0xFFCA8659);
  }

  @override
  bool shouldRepaint(_CustomerPortrait oldDelegate) => false;
}
