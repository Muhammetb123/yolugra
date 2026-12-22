import 'package:flutter/material.dart';

/// A short dashed arrow between two places written on one line.
class DashedArrow extends StatelessWidget {
  const DashedArrow({super.key});

  static const _size = Size(24, 10);

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: _size, painter: _DashedArrowPainter(Theme.of(context).colorScheme.onSurfaceVariant));
}

class _DashedArrowPainter extends CustomPainter {
  const _DashedArrowPainter(this.color);

  final Color color;

  static const _dash = 3.0;
  static const _gap = 2.5;
  static const _head = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final middle = size.height / 2;
    for (var x = 0.0; x + _dash < size.width - _head; x += _dash + _gap) {
      canvas.drawLine(Offset(x, middle), Offset(x + _dash, middle), paint);
    }
    final head = Path()
      ..moveTo(size.width - _head, middle - _head)
      ..lineTo(size.width, middle)
      ..lineTo(size.width - _head, middle + _head);
    canvas.drawPath(head, paint);
  }

  @override
  bool shouldRepaint(_DashedArrowPainter old) => old.color != color;
}
