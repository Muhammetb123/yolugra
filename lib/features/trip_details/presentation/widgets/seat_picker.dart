import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_icons.dart';

/// The number of seats as big tiles with a seat on each, four to a row; the chosen one is filled blue.
/// Shows one tile per free seat, at least one so the choice never disappears.
class SeatPicker extends StatelessWidget {
  const SeatPicker({super.key, required this.free, required this.selected, required this.onSelected});

  final int free;
  final int selected;
  final ValueChanged<int> onSelected;

  static const _perRow = 4;
  static const _gap = 8.0;
  static const _tileHeight = 72.0;

  @override
  Widget build(BuildContext context) {
    final count = free < 1 ? 1 : free;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - _gap * (_perRow - 1)) / _perRow;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (var n = 1; n <= count; n++)
              SizedBox(
                width: width,
                height: _tileHeight,
                child: _SeatTile(seats: n, isSelected: n == selected, onTap: () => onSelected(n)),
              ),
          ],
        );
      },
    );
  }
}

class _SeatTile extends StatelessWidget {
  const _SeatTile({required this.seats, required this.isSelected, required this.onTap});

  final int seats;
  final bool isSelected;
  final VoidCallback onTap;

  static const _radius = 18.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = isSelected ? scheme.onPrimary : scheme.primary;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? scheme.primary : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: isSelected ? BorderSide.none : const BorderSide(color: AppColors.sky, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(_radius),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(AppIcons.seat, color: foreground),
              const SizedBox(height: 4),
              Text(
                '$seats',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
