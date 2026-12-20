import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/theme/app_theme.dart';

/// Free seats: amber when one is left, red when none, soft blue otherwise.
class SeatsPill extends StatelessWidget {
  const SeatsPill({super.key, required this.free});

  final int free;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground, text) = switch (free) {
      0 => (scheme.errorContainer, scheme.onErrorContainer, l.seatsLeft(0)),
      1 => (AppColors.amber, AppColors.ink, l.seatsLeft(1)),
      _ => (scheme.primaryContainer, scheme.onPrimaryContainer, l.seatsCount(free)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(14)),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: foreground, fontWeight: FontWeight.w700),
      ),
    );
  }
}
