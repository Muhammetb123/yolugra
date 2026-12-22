import 'package:flutter/material.dart';

/// An icon and a short text that takes only the width it needs, so several fit on one line.
class ReviewFact extends StatelessWidget {
  const ReviewFact({super.key, required this.icon, required this.text, this.semanticLabel, this.muted = false});

  final IconData icon;
  final String text;

  /// Read aloud instead of [text] when the icon alone carries part of the meaning.
  final String? semanticLabel;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: muted ? scheme.onSurfaceVariant : scheme.primary),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            semanticsLabel: semanticLabel,
            style: theme.textTheme.bodyMedium?.copyWith(
              letterSpacing: 0,
              color: muted ? scheme.onSurfaceVariant : null,
            ),
          ),
        ),
      ],
    );
  }
}
