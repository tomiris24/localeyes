import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// The LocalEyes wordmark: a map pin with an eye in it, and the name.
///
/// Drawn rather than shipped as an image, so it stays sharp at any size and
/// can take the colour of whatever it sits on — white over a photograph,
/// violet on a page.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.color, this.size = 22, this.showName = true});

  final Color? color;
  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final Color tint = color ?? context.palette.brandDeep;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: size * 1.15,
          height: size * 1.4,
          child: CustomPaint(painter: _PinPainter(tint)),
        ),
        if (showName) ...<Widget>[
          SizedBox(width: size * 0.38),
          Text(
            'LocalEyes',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: size * 0.95,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
              color: tint,
            ),
          ),
        ],
      ],
    );
  }
}

class _PinPainter extends CustomPainter {
  _PinPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double r = size.width * 0.42;
    final Offset head = Offset(size.width / 2, r + stroke.strokeWidth / 2);

    // The pin: a circle that comes to a point at the bottom.
    final Path pin = Path()
      ..addArc(Rect.fromCircle(center: head, radius: r), 2.6, 4.1)
      ..moveTo(head.dx - r * 0.72, head.dy + r * 0.69)
      ..lineTo(head.dx, size.height - stroke.strokeWidth / 2)
      ..lineTo(head.dx + r * 0.72, head.dy + r * 0.69);
    canvas.drawPath(pin, stroke);

    // The eye inside it.
    canvas.drawCircle(head, r * 0.3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PinPainter oldDelegate) => oldDelegate.color != color;
}

/// The curved white sheet that the sign-in form sits on, overlapping the
/// photograph above it.
class SheetClipper extends CustomClipper<Path> {
  const SheetClipper();

  @override
  Path getClip(Size size) {
    final double curve = size.height * 0.085;
    return Path()
      ..moveTo(0, curve)
      ..quadraticBezierTo(size.width * 0.28, -curve * 0.55, size.width * 0.62, curve * 0.62)
      ..quadraticBezierTo(size.width * 0.84, curve * 1.35, size.width, curve * 0.3)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(SheetClipper oldClipper) => false;
}
