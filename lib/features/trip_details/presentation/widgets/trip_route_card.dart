import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../trips/domain/trip.dart';
import '../../../trips/presentation/widgets/route_timeline.dart';
import '../../../trips/presentation/widgets/seats_pill.dart';
import '../../../trips/presentation/widgets/trip_labels.dart';

/// The trip's ticket at the top of its screen, pulled up over the blue header: the route as a road with
/// times and meeting points, then the price per seat and the free seats on the passenger's part.
class TripRouteCard extends StatelessWidget {
  const TripRouteCard({super.key, required this.trip, this.highlight});

  final Trip trip;

  /// The passenger's part of the route, from their search; the rest of the road is muted.
  final (int, int)? highlight;

  static const _shadowAlpha = 0.12;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.tripRoute, style: theme.textTheme.titleMedium)),
              TripStatusChip(trip.status),
            ],
          ),
          const SizedBox(height: 14),
          RouteTimeline(stops: trip.stops, highlight: highlight),
          Text(l.tripEstimateNote, style: muted),
          const Divider(height: 24),
          _PriceRow(trip: trip, segment: highlight ?? trip.defaultSegment),
        ],
      ),
    );
  }
}

/// The price per seat on the left, the free seats on the right.
class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.trip, required this.segment});

  final Trip trip;
  final (int, int) segment;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final free = trip.freeSeats(segment.$1, segment.$2);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Formatters.of(context).price(trip.price),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                trip.priceNegotiable ? '${l.tripPerSeat} · ${l.tripNegotiable}' : l.tripPerSeat,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SeatsPill(free: free),
            const SizedBox(height: 4),
            Text(
              l.myTripsSeatsBooked(trip.seatsTotal - free, trip.seatsTotal),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}
