import 'package:flutter/material.dart';

import 'brand_header.dart';

/// The blue header with [header] on it and [child] below, pulled up over the header by [overlap].
///
/// Both are one box on purpose: a list gives taps to an item only inside the place it was laid out at, so as
/// separate list items the part of [child] over the header would be seen but would not react.
class HeaderOverlap extends StatelessWidget {
  const HeaderOverlap({
    super.key,
    required this.overlap,
    required this.header,
    required this.child,
    this.showRoad = false,
  });

  final double overlap;
  final Widget header;
  final Widget child;

  /// Draws the faint road curve on the header.
  final bool showRoad;

  static const _sidePadding = EdgeInsets.symmetric(horizontal: 16);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BrandHeader(showRoad: showRoad, overlap: overlap, child: header),
      Transform.translate(
        offset: BrandHeader.overlapOffset(overlap),
        child: Padding(padding: _sidePadding, child: child),
      ),
    ],
  );
}
