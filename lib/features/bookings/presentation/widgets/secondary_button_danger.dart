import 'package:flutter/material.dart';

/// An outlined button in the error colour for a destructive action, with a spinner while
/// [loading].
class SecondaryButtonDanger extends StatelessWidget {
  const SecondaryButtonDanger({super.key, required this.label, required this.onPressed, this.loading = false});

  final String label;
  final VoidCallback onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: error,
        side: BorderSide(color: error.withValues(alpha: 0.5)),
      ),
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : Text(label),
    );
  }
}
