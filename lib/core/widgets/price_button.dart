import 'package:flutter/material.dart';

/// The main action of a booking with the money on it: the label on the left, [price] in a lighter
/// pill on the right. Without a price it is a plain filled button; while [loading] it shows a spinner.
class PriceButton extends StatelessWidget {
  const PriceButton({super.key, required this.label, required this.onPressed, this.price, this.loading = false});

  final String label;
  final String? price;
  final VoidCallback? onPressed;
  final bool loading;

  static const _pillHeight = 42.0;
  static const _pillAlpha = 0.16;
  static const _spinnerSize = 22.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onPrimary = theme.colorScheme.onPrimary;
    final Widget child;
    if (loading) {
      child = SizedBox.square(
        dimension: _spinnerSize,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: theme.colorScheme.primary),
      );
    } else if (price == null) {
      child = Text(label);
    } else {
      child = Row(
        children: [
          Expanded(child: Text(label, overflow: TextOverflow.ellipsis)),
          Container(
            height: _pillHeight,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: onPrimary.withValues(alpha: _pillAlpha),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(price!, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      );
    }
    return FilledButton(
      onPressed: loading ? null : onPressed,
      style: price == null || loading ? null : FilledButton.styleFrom(padding: const EdgeInsets.fromLTRB(20, 0, 8, 0)),
      child: child,
    );
  }
}
