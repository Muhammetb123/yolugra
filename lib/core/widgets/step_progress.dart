import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// The steps of a form as short bars on a blue header; the first [current] of [total] are filled.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total});

  final int current;
  final int total;

  static const _height = 4.0;
  static const _gap = 6.0;
  static const _trackAlpha = 0.24;
  static const _fill = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: _gap,
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: AnimatedContainer(
              duration: _fill,
              height: _height,
              decoration: BoxDecoration(
                color: i < current ? AppColors.amber : Colors.white.withValues(alpha: _trackAlpha),
                borderRadius: BorderRadius.circular(_height / 2),
              ),
            ),
          ),
      ],
    );
  }
}
