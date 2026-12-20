import 'package:flutter/material.dart';

/// A number between [min] and [max] with round minus and plus buttons, and an optional [label] and [icon]
/// in front: passengers, seats.
class CounterField extends StatelessWidget {
  const CounterField({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.label,
    this.icon,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final String? label;
  final IconData? icon;

  static const _buttonSize = 44.0;
  static const _valueWidth = 32.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        if (icon != null) ...[Icon(icon, color: scheme.onSurfaceVariant), const SizedBox(width: 12)],
        if (label != null) Expanded(child: Text(label!, style: theme.textTheme.bodyLarge)),
        IconButton.outlined(
          constraints: const BoxConstraints.tightFor(width: _buttonSize, height: _buttonSize),
          style: IconButton.styleFrom(side: BorderSide(color: scheme.outlineVariant, width: 1.5)),
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_rounded),
        ),
        SizedBox(
          width: _valueWidth,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        IconButton.filledTonal(
          constraints: const BoxConstraints.tightFor(width: _buttonSize, height: _buttonSize),
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
