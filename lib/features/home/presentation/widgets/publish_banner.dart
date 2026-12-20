import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/theme/app_theme.dart';

/// Invitation to publish a trip, on the warm background. Shown to newcomers only (see HomeState).
class PublishBanner extends StatelessWidget {
  const PublishBanner({super.key, required this.onPressed});
  final VoidCallback onPressed;

  static const _iconSize = 44.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final onPeach = theme.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.peach, borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _iconSize,
            height: _iconSize,
            decoration: const BoxDecoration(color: AppColors.amber, shape: BoxShape.circle),
            child: const Icon(Icons.directions_car_rounded, color: AppColors.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.homePublishTitle, style: onPeach.titleMedium),
                const SizedBox(height: 2),
                Text(l.homePublishSubtitle, style: onPeach.bodyMedium),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: onPressed,
                  child: Text(l.homePublishButton),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
