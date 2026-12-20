import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import 'road_pin.dart';

/// The route drawn as a road, the motif of the Ýolugra mark: a blue strip with white centre dashes, a ring
/// where it starts and an amber pin where it ends. Vertical between a departure and an arrival stacked above
/// each other, horizontal between two places side by side. It fills the length its parent gives it.
class RoadRail extends StatelessWidget {
  const RoadRail({super.key, this.axis = Axis.vertical, this.thickness = 8, this.showStart = true});

  final Axis axis;

  /// Width of the road strip itself.
  final double thickness;

  /// Whether a ring marks the start; a horizontal road between two labelled places leaves it out.
  final bool showStart;

  static const _ringSize = 14.0;

  @override
  Widget build(BuildContext context) {
    final road = Expanded(
      child: CustomPaint(
        painter: _RoadPainter(axis: axis, color: AppColors.brand),
        child: axis == Axis.vertical ? SizedBox(width: thickness) : SizedBox(height: thickness),
      ),
    );
    const pin = RoadPin();
    final children = [if (showStart) const _Ring(size: _ringSize), road, pin];
    return axis == Axis.vertical
        ? SizedBox(
            width: RoadPin.size.width,
            child: Column(children: children),
          )
        : SizedBox(
            height: RoadPin.size.height,
            child: Row(children: children),
          );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Theme.of(context).colorScheme.surface,
      border: Border.all(color: AppColors.brand, width: 4),
    ),
  );
}

/// A rounded strip with dashed white centre line.
class _RoadPainter extends CustomPainter {
  _RoadPainter({required this.axis, required this.color});

  final Axis axis;
  final Color color;

  static const _dash = 5.0;
  static const _gap = 5.0;
  static const _lineWidth = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = Radius.circular(axis == Axis.vertical ? size.width / 2 : size.height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), Paint()..color = color);
    final line = Paint()
      ..color = Colors.white
      ..strokeWidth = _lineWidth;
    final length = axis == Axis.vertical ? size.height : size.width;
    final inset = radius.x;
    for (var at = inset; at < length - inset; at += _dash + _gap) {
      final end = (at + _dash).clamp(0, length - inset).toDouble();
      final (a, b) = axis == Axis.vertical
          ? (Offset(size.width / 2, at), Offset(size.width / 2, end))
          : (Offset(at, size.height / 2), Offset(end, size.height / 2));
      canvas.drawLine(a, b, line);
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.axis != axis || old.color != color;
}
