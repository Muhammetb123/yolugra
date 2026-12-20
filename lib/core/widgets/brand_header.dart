import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_theme.dart';

/// The blue band at the top of the main screens, rounded at the bottom, with white text and icons.
/// [overlap] adds room at the bottom for a card that the page pulls up over the band
/// (see [BrandHeader.overlapOffset]); [showRoad] draws the faint road curve of the home and search screens.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.child, this.overlap = 0, this.showRoad = false});

  final Widget child;
  final double overlap;
  final bool showRoad;

  static const _radius = 32.0;
  static const _padding = EdgeInsets.fromLTRB(16, 12, 16, 18);
  static const _roadSize = Size(260, 200);

  /// The offset that moves the content after the header up by [overlap], onto the band.
  static Offset overlapOffset(double overlap) => Offset(0, -overlap);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onBrand = theme.copyWith(
      textTheme: theme.textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
      iconTheme: const IconThemeData(color: Colors.white),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: AppColors.brand,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(_radius)),
        ),
        child: Stack(
          children: [
            if (showRoad)
              Positioned(
                right: -40,
                top: 0,
                child: CustomPaint(size: _roadSize, painter: _CurvePainter()),
              ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: _padding + EdgeInsets.only(bottom: overlap),
                child: Theme(data: onBrand, child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A wide, faint road curving up to the top right corner.
class _CurvePainter extends CustomPainter {
  static const _roadWidth = 30.0;
  static const _opacity = 0.35;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.15, h * 1.05)
      ..cubicTo(w * 0.27, h * 0.6, w * 0.58, h * 0.6, w * 0.65, h * 0.3)
      ..cubicTo(w * 0.72, 0, w * 0.88, -h * 0.05, w * 1.04, -h * 0.05);
    final road = Paint()
      ..color = AppColors.sky.withValues(alpha: _opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _roadWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, road);
    final dashes = Paint()
      ..color = Colors.white.withValues(alpha: _opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 20) {
        canvas.drawPath(metric.extractPath(at, at + 10), dashes);
      }
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) => false;
}
