import 'package:flutter/material.dart';

/// A square icon button on the blue header: white icon on a translucent white tile.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  final Widget icon;
  final String tooltip;
  final VoidCallback onPressed;

  static const _size = 44.0;
  static const _tileAlpha = 0.16;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: icon,
    color: Colors.white,
    constraints: const BoxConstraints.tightFor(width: _size, height: _size),
    style: IconButton.styleFrom(
      backgroundColor: Colors.white.withValues(alpha: _tileAlpha),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
