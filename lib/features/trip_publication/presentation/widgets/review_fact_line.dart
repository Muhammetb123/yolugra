import 'package:flutter/material.dart';

import 'review_fact.dart';

/// Facts on one line with [separator] between them (a dot by default); they wrap when the line is too narrow.
class ReviewFactLine extends StatelessWidget {
  const ReviewFactLine({super.key, required this.facts, this.separator = const _Dot()});

  final List<ReviewFact> facts;
  final Widget separator;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, fact) in facts.indexed) ...[if (i > 0) separator, fact],
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  static const _size = 4.0;

  @override
  Widget build(BuildContext context) => Container(
    width: _size,
    height: _size,
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.outline, shape: BoxShape.circle),
  );
}
