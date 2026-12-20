import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// A card shaped like a ticket: [top] (the journey), a dashed tear line with notches at both sides, then
/// [bottom] (who drives, how many seats). Tapping anywhere calls [onTap].
class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.top, required this.bottom, this.onTap});

  final Widget top;
  final Widget bottom;
  final VoidCallback? onTap;

  static const _padding = EdgeInsets.fromLTRB(16, 14, 16, 14);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(padding: _padding, child: top),
            _TearLine(notchColor: theme.scaffoldBackgroundColor, lineColor: theme.colorScheme.outlineVariant),
            Padding(padding: _padding, child: bottom),
          ],
        ),
      ),
    );
  }
}

/// The dashed line between the halves, with a half circle cut out of each edge.
class _TearLine extends StatelessWidget {
  const _TearLine({required this.notchColor, required this.lineColor});

  final Color notchColor;
  final Color lineColor;

  static const _height = 20.0;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.fromHeight(_height),
    painter: _TearPainter(notchColor: notchColor, lineColor: lineColor),
  );
}

class _TearPainter extends CustomPainter {
  _TearPainter({required this.notchColor, required this.lineColor});

  final Color notchColor;
  final Color lineColor;

  static const _notch = 10.0;
  static const _dash = 6.0;
  static const _gap = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final notch = Paint()..color = notchColor;
    canvas.drawCircle(Offset(0, y), _notch, notch);
    canvas.drawCircle(Offset(size.width, y), _notch, notch);
    final line = Paint()
      ..color = lineColor
      ..strokeWidth = 2;
    for (var x = _notch + 6; x < size.width - _notch - 6; x += _dash + _gap) {
      canvas.drawLine(Offset(x, y), Offset(x + _dash, y), line);
    }
  }

  @override
  bool shouldRepaint(_TearPainter old) => old.notchColor != notchColor || old.lineColor != lineColor;
}
