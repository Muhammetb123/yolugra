import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/road_pin.dart';
import '../../domain/trip.dart';

/// The route as a vertical timeline. Stops outside [highlight] are dimmed, so a
/// passenger sees which part of the journey is theirs.
class RouteTimeline extends StatelessWidget {
  const RouteTimeline({super.key, required this.stops, this.highlight, this.showMeetingPoints = true});

  final List<TripStop> stops;
  final (int, int)? highlight;
  final bool showMeetingPoints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fmt = Formatters.of(context);
    final l = context.l10n;
    final lang = context.languageCode;
    return Column(
      children: [
        for (final s in stops)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 52,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      s.plannedAt == null ? '' : fmt.time(s.plannedAt!),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _inRange(s.order) ? null : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                _Rail(
                  first: s.order == 0,
                  last: s.order == stops.length - 1,
                  active: _inRange(s.order),
                  activeBelow: _segmentActive(s.order),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.location.name(lang),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: _inRange(s.order) ? null : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (showMeetingPoints && (s.meetingPoint?.isNotEmpty ?? false))
                          Text(
                            s.meetingPoint!,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        if (s.order != 0 && s.order != stops.length - 1 && s.type != StopType.both)
                          Text(
                            s.type == StopType.pickup ? l.tripStopPickupOnly : l.tripStopDropoffOnly,
                            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.secondary),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  bool _inRange(int order) => highlight == null || (order >= highlight!.$1 && order <= highlight!.$2);
  bool _segmentActive(int order) => highlight == null || (order >= highlight!.$1 && order < highlight!.$2);
}

/// One stop's piece of the road: a ring where the route starts, a small ring at a stop on the way, the
/// amber pin at the end, and the road down to the next stop. The passenger's part is blue, the rest muted.
class _Rail extends StatelessWidget {
  const _Rail({required this.first, required this.last, required this.active, required this.activeBelow});

  final bool first;
  final bool last;
  final bool active;
  final bool activeBelow;

  static const _ringSize = 14.0;
  static const _stopSize = 10.0;
  static const _roadWidth = 6.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.outlineVariant;
    final Widget marker;
    if (last) {
      marker = RoadPin(color: active ? AppColors.amber : muted);
    } else {
      final size = first ? _ringSize : _stopSize;
      marker = Container(
        margin: const EdgeInsets.only(top: 4),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.surface,
          border: Border.all(color: active ? AppColors.brand : muted, width: first ? 4 : 3),
        ),
      );
    }
    return SizedBox(
      width: RoadPin.size.width,
      child: Column(
        children: [
          marker,
          if (!last)
            Expanded(
              child: Container(
                width: _roadWidth,
                margin: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                  color: activeBelow ? AppColors.brand : muted,
                  borderRadius: BorderRadius.circular(_roadWidth / 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
