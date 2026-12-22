import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';

/// One block of the review card: a heading with a round edit button over its facts.
class ReviewSection extends StatelessWidget {
  const ReviewSection({super.key, required this.title, required this.onEdit, required this.child});

  final String title;
  final VoidCallback onEdit;
  final Widget child;

  static const _editSize = 36.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              IconButton.outlined(
                tooltip: context.l10n.commonEdit,
                onPressed: onEdit,
                iconSize: 18,
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(_editSize),
                  minimumSize: const Size.square(_editSize),
                  padding: EdgeInsets.zero,
                  foregroundColor: scheme.onSurfaceVariant,
                  side: BorderSide(color: scheme.outlineVariant),
                  shape: const CircleBorder(),
                ),
                icon: const Icon(Icons.edit_rounded),
              ),
            ],
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}
