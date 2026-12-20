import 'package:flutter/material.dart';

import '../../../../core/widgets/road_rail.dart';

/// The upper half of a trip or booking ticket: the day, then departure over arrival joined by the road,
/// the duration between them, and [trailing] (price or status) on the right.
class TicketJourney extends StatelessWidget {
  const TicketJourney({
    super.key,
    required this.day,
    required this.departTime,
    required this.arriveTime,
    required this.from,
    required this.to,
    this.duration,
    this.trailing,
  });

  final String day;
  final String departTime;
  final String arriveTime;
  final String from;
  final String to;
  final String? duration;
  final Widget? trailing;

  /// Leaves the road between the two times long enough to read as a road.
  static const _routeMinHeight = 84.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800);
    final place = theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(day, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _routeMinHeight),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(departTime, style: time),
                    Text(arriveTime, style: time),
                  ],
                ),
                const SizedBox(width: 12),
                const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: RoadRail(thickness: 6)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(from, style: place, overflow: TextOverflow.ellipsis),
                      if (duration != null) Text(duration!, style: muted),
                      Text(to, style: place, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
