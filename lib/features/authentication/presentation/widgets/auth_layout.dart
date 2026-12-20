import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/brand_header.dart';

/// The frame of the sign-in screens: the blue header with [top] (logo or back, and actions), the big
/// [title] and [subtitle], then the form [children] on a white card pulled up over the header, and
/// [footer] under the card.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.top,
    required this.title,
    this.subtitle,
    required this.children,
    this.footer = const [],
  });

  final Widget top;
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final List<Widget> footer;

  /// How far the form card reaches up over the header.
  static const _overlap = 40.0;
  static const _shadowAlpha = 0.12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 24),
        children: [
          BrandHeader(
            showRoad: true,
            overlap: _overlap,
            child: Builder(
              builder: (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  top,
                  const SizedBox(height: 24),
                  Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(subtitle!, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.skyTint)),
                  ],
                ],
              ),
            ),
          ),
          Transform.translate(
            offset: BrandHeader.overlapOffset(_overlap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.brand.withValues(alpha: _shadowAlpha),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                  ),
                  ...footer,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
