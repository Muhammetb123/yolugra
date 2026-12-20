import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/rating.dart';
import '../../../../core/widgets/ticket_card.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../profile/presentation/widgets/user_labels.dart';
import '../../domain/trip.dart';
import 'ticket_journey.dart';
import 'trip_labels.dart';

/// A trip in a list, as a ticket: the day, times and matched route part joined by the road, and the price
/// (or the trip's status for its driver); below the tear line the driver, car and free seats.
class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, required this.onTap, this.showStatus = false, this.footer});

  final Trip trip;
  final VoidCallback onTap;
  final bool showStatus;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final fmt = Formatters.of(context);
    final lang = context.languageCode;
    final (from, to) = trip.defaultSegment;
    final pickup = trip.stops[from];
    final dropoff = trip.stops[to];
    final depart = pickup.plannedAt ?? trip.departsAt;
    final arrive = dropoff.plannedAt ?? trip.arrivesAt;
    final free = trip.match?.freeSeats ?? trip.freeSeats(from, to);
    final amenities = l.amenityLines(trip.amenities).take(3);
    final duration = fmt.duration(arrive.difference(depart));

    return TicketCard(
      onTap: onTap,
      top: TicketJourney(
        day: fmt.relativeDay(depart),
        departTime: fmt.time(depart),
        arriveTime: '≈${fmt.time(arrive)}',
        from: pickup.location.name(lang),
        to: dropoff.location.name(lang),
        duration: trip.stops.length > 2 && to - from > 1 ? '· · ·  $duration' : duration,
        trailing: showStatus
            ? TripStatusChip(trip.status)
            : Text(
                fmt.price(trip.price),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DriverRow(trip: trip, free: free),
          if (amenities.isNotEmpty) ...[const SizedBox(height: 10), _AmenityLine(items: amenities.toList())],
          if (footer != null) ...[const SizedBox(height: 12), footer!],
        ],
      ),
    );
  }
}

/// The driver with rating and car, and the free seats.
class _DriverRow extends StatelessWidget {
  const _DriverRow({required this.trip, required this.free});

  final Trip trip;
  final int free;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final vehicle = trip.vehicle;
    return Row(
      children: [
        UserAvatar(name: trip.driver.fullName, photoUrl: trip.driver.photoUrl, radius: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.userName(trip.driver), style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
              if (!trip.driver.deleted)
                RatingBadge(average: trip.driver.ratingAvg, count: trip.driver.ratingCount, compact: true),
              if (vehicle != null)
                Text('${vehicle.title} · ${vehicle.color}', style: muted, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _SeatsPill(free: free),
      ],
    );
  }
}

/// Free seats: amber when one is left, red when none, soft blue otherwise.
class _SeatsPill extends StatelessWidget {
  const _SeatsPill({required this.free});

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

/// Up to three amenities with their icons.
class _AmenityLine extends StatelessWidget {
  const _AmenityLine({required this.items});

  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final (icon, text) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(text, style: theme.textTheme.bodySmall?.copyWith(color: color)),
            ],
          ),
      ],
    );
  }
}
