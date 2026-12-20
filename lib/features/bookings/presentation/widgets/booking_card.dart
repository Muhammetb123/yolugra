import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/ticket_card.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../profile/presentation/widgets/user_labels.dart';
import '../../../trips/presentation/widgets/ticket_journey.dart';
import '../../../trips/presentation/widgets/trip_labels.dart';
import '../../domain/booking.dart';

/// A passenger's booking as a ticket: the booked part of the route with its times and the status; below the
/// tear line the driver, the booked seats and the price.
class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking, required this.onTap});

  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final fmt = Formatters.of(context);
    final lang = context.languageCode;
    final trip = booking.trip;
    final depart = booking.pickup?.plannedAt ?? trip?.departsAt;
    final arrive = booking.dropoff?.plannedAt ?? trip?.arrivesAt;
    return TicketCard(
      onTap: onTap,
      top: TicketJourney(
        day: depart == null ? '' : fmt.relativeDay(depart),
        departTime: depart == null ? '' : fmt.time(depart),
        arriveTime: arrive == null ? '' : '≈${fmt.time(arrive)}',
        from: booking.pickup?.location.name(lang) ?? '',
        to: booking.dropoff?.location.name(lang) ?? '',
        duration: depart == null || arrive == null ? null : fmt.duration(arrive.difference(depart)),
        trailing: BookingStatusChip(booking.status),
      ),
      bottom: trip == null
          ? Text(l.seatsCount(booking.seats), style: theme.textTheme.bodyMedium)
          : Row(
              children: [
                UserAvatar(name: trip.driver.fullName, photoUrl: trip.driver.photoUrl, radius: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.userName(trip.driver),
                    style: theme.textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${l.seatsCount(booking.seats)} · ${fmt.price(trip.price)}',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
    );
  }
}
