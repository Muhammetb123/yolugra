import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import 'header_icon_button.dart';

/// The top row of an inner screen on the blue header: back, a title with a subtitle under it, and
/// [actions] on the right. Place it inside a BrandHeader, which makes the text white.
class BrandTitleBar extends StatelessWidget {
  const BrandTitleBar({super.key, required this.title, this.subtitle, this.actions = const []});

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        HeaderIconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        const SizedBox(width: _gap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleMedium, overflow: TextOverflow.ellipsis),
              if (subtitle != null) Text(subtitle!, style: text.bodySmall, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        for (final action in actions) ...[const SizedBox(width: _gap), action],
      ],
    );
  }
}
