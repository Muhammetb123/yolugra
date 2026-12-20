import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// The location pin that ends every road in the app: amber with a white hole, tip at the bottom centre.
class RoadPin extends StatelessWidget {
  const RoadPin({super.key, this.color = AppColors.amber});

  /// The pin's fill; a stop outside the passenger's part of the route gets a muted one.
  final Color color;

  /// The pin's box; the tip touches its bottom edge.
  static const size = Size(18, 22);

  @override
  Widget build(BuildContext context) => CustomPaint(size: size, painter: _PinPainter(color));
}

class _PinPainter extends CustomPainter {
  _PinPainter(this.color);

  final Color color;

  /// The hole's radius as a share of the pin's head.
  static const _holeShare = 0.36;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w / 2;
    final path = Path()
      ..moveTo(w / 2, h)
      ..cubicTo(w * 0.2, h * 0.72, 0, h * 0.55, 0, r)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..cubicTo(w, h * 0.55, w * 0.8, h * 0.72, w / 2, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawCircle(Offset(w / 2, r), r * _holeShare, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_PinPainter old) => old.color != color;
}
