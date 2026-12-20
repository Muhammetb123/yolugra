import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import 'road_pin.dart';

/// The picture of an empty list: a road curving up over a warm peach spot to an amber pin.
class RoadIllustration extends StatelessWidget {
  const RoadIllustration({super.key});

  static const _size = Size(168, 140);
  static const _pinSize = Size(30, 37);

  /// Where the road ends and the pin's tip stands.
  static const _end = Offset(140, 50);

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: _size,
    child: Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _RoadPainter())),
        Positioned(
          left: _end.dx - _pinSize.width / 2,
          top: _end.dy - _pinSize.height,
          child: SizedBox.fromSize(
            size: _pinSize,
            child: const FittedBox(child: RoadPin()),
          ),
        ),
      ],
    ),
  );
}

class _RoadPainter extends CustomPainter {
  static const _roadWidth = 22.0;
  static const _dash = 8.0;
  static const _lineWidth = 2.5;

  /// The peach spot behind the road, in the picture's 168×140 box.
  static const _spot = Rect.fromLTWH(4, 18, 160, 120);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(_spot, Paint()..color = AppColors.peach);
    final road = Path()
      ..moveTo(30, size.height)
      ..cubicTo(46, 100, 110, 104, 116, 78)
      ..cubicTo(122, 52, 128, 56, RoadIllustration._end.dx, RoadIllustration._end.dy);
    canvas.drawPath(
      road,
      Paint()
        ..color = AppColors.brand
        ..style = PaintingStyle.stroke
        ..strokeWidth = _roadWidth
        ..strokeCap = StrokeCap.round,
    );
    final dashes = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = _lineWidth;
    for (final PathMetric metric in road.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash * 2) {
        canvas.drawPath(metric.extractPath(at, at + _dash), dashes);
      }
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) => false;
}
