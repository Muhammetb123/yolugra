import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_icons.dart';

/// Invitation to publish a trip over a photo of an evening road to the city: dark on the left for the text,
/// the city on the right. Shown while the user has no trip of their own coming up (see HomeState).
class PublishBanner extends StatelessWidget {
  const PublishBanner({super.key, this.isCompact = false, required this.onPressed});

  /// Tighter padding, for short screens.
  final bool isCompact;
  final VoidCallback onPressed;

  static const _photo = AssetImage('assets/images/publish_banner.jpg');
  static const _titleSize = 20.0;

  /// The part of the width the description may take, so that it stays off the city.
  static const _textWidth = 0.72;

  /// Darkens the photo under the text; it ends before the city.
  static const _shadeAlpha = 0.45;
  static const _shadeEnd = 0.8;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white);
    final radius = BorderRadius.circular(AppTheme.cardRadius);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.brandDark,
        borderRadius: radius,
        image: const DecorationImage(image: _photo, fit: BoxFit.cover, alignment: Alignment.centerRight),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            colors: [
              Colors.black.withValues(alpha: _shadeAlpha),
              Colors.transparent,
            ],
            stops: const [0, _shadeEnd],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: isCompact ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.homePublishTitle,
                style: text.titleLarge?.copyWith(fontSize: _titleSize, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              FractionallySizedBox(
                widthFactor: _textWidth,
                child: Text(l.homePublishSubtitle, style: text.bodyMedium?.copyWith(letterSpacing: 0)),
              ),
              SizedBox(height: isCompact ? 8 : 12),
              _Action(label: l.homePublishButton, onPressed: onPressed),
            ],
          ),
        ),
      ),
    );
  }
}

/// The amber button and, across from it, the free seat it offers.
class _Action extends StatelessWidget {
  const _Action({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  static const _height = 46.0;
  static const _seatSize = 40.0;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, _height),
              backgroundColor: AppColors.amber,
              foregroundColor: AppColors.ink,
              padding: const EdgeInsets.symmetric(horizontal: 18),
            ),
            onPressed: onPressed,
            icon: const Icon(Icons.add_rounded),
            label: Text(label),
          ),
        ),
        const SizedBox(width: 12),
        const Icon(AppIcons.seat, size: _seatSize, color: Colors.white),
      ],
    );
  }
}
