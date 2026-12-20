import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';

/// One tab of [AppNavigationBar].
class AppNavigationItem {
  const AppNavigationItem({required this.icon, required this.selectedIcon, required this.label});

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// The bottom bar of the main shell. The tab at [actionIndex] is the main action (publish a trip): a raised
/// amber circle that stands out of the bar. The selected tab sits in a soft blue pill.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.actionIndex,
  });

  final List<AppNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final int actionIndex;

  static const _height = 72.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: _height,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: i == actionIndex
                      ? _ActionTab(item: items[i], onTap: () => onSelected(i))
                      : _Tab(item: items[i], isSelected: i == selectedIndex, onTap: () => onSelected(i)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.isSelected, required this.onTap});

  final AppNavigationItem item;
  final bool isSelected;
  final VoidCallback onTap;

  static const _pill = Size(56, 30);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant;
    return Semantics(
      selected: isSelected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: kThemeAnimationDuration,
              width: _pill.width,
              height: _pill.height,
              decoration: BoxDecoration(
                color: isSelected ? theme.colorScheme.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(_pill.height / 2),
              ),
              child: Icon(isSelected ? item.selectedIcon : item.icon, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The amber button raised above the bar: [OverflowBox] lets it stand taller than the bar. Amber always
/// carries dark content.
class _ActionTab extends StatelessWidget {
  const _ActionTab({required this.item, required this.onTap});

  final AppNavigationItem item;
  final VoidCallback onTap;

  static const _size = 56.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: OverflowBox(
          maxHeight: double.infinity,
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: _size,
                  height: _size,
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.colorScheme.surface, width: 4),
                  ),
                  child: Icon(item.icon, color: AppColors.ink),
                ),
                const SizedBox(height: 2),
                Text(item.label, style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
