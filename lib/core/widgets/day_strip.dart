import 'package:flutter/material.dart';

import '../../app/localization/l10n.dart';
import '../../app/theme/app_theme.dart';
import '../utils/formatters.dart';

/// Today and the next days as one-tap tiles, then a calendar tile for any other date. Tapping the selected
/// day again clears it ("any day"). A date outside the tiles shows on the calendar tile, selected.
class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onPickOther,
    this.now,
    this.isCompact = false,
  });

  final DateTime? selected;
  final ValueChanged<DateTime?> onSelected;
  final VoidCallback onPickOther;

  /// The clock; tests pass a fixed one.
  final DateTime? now;

  /// Lower tiles, for short screens.
  final bool isCompact;

  /// Today plus this many following days get a tile of their own.
  static const quickDays = 4;
  static const _tileHeight = 64.0;
  static const _compactTileHeight = 56.0;
  static const _calendarWidth = 52.0;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(now ?? DateTime.now());
    final days = [for (var i = 0; i < quickDays; i++) today.add(Duration(days: i))];
    final picked = selected == null ? null : DateUtils.dateOnly(selected!);
    final isOther = picked != null && !days.contains(picked);
    final fmt = Formatters.of(context);
    return SizedBox(
      height: isCompact ? _compactTileHeight : _tileHeight,
      child: Row(
        children: [
          for (final day in days) ...[
            Expanded(
              child: _DayTile(
                top: day == today ? context.l10n.dateToday : fmt.weekdayShort(day),
                main: '${day.day}',
                isSelected: day == picked,
                onTap: () => onSelected(day == picked ? null : day),
              ),
            ),
            const SizedBox(width: _gap),
          ],
          SizedBox(
            width: _calendarWidth,
            child: isOther
                ? _DayTile(top: fmt.monthShort(picked), main: '${picked.day}', isSelected: true, onTap: onPickOther)
                : _CalendarTile(onTap: onPickOther, label: MaterialLocalizations.of(context).datePickerHelpText),
          ),
        ],
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({required this.top, required this.main, required this.isSelected, required this.onTap});

  final String top;
  final String main;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = isSelected ? scheme.onPrimary : scheme.onSurface;
    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? scheme.primary : theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                top,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(color: isSelected ? fg : scheme.onSurfaceVariant),
              ),
              Text(
                main,
                style: theme.textTheme.titleLarge?.copyWith(color: fg, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the date picker; drawn with a dashed-looking soft border to read as "other".
class _CalendarTile extends StatelessWidget {
  const _CalendarTile({required this.onTap, required this.label});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppColors.sky, width: 1.5),
    ),
    child: InkWell(
      customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: onTap,
      child: Tooltip(
        message: label,
        child: Center(child: Icon(Icons.calendar_month_rounded, color: Theme.of(context).colorScheme.primary)),
      ),
    ),
  );
}
