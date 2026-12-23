import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../trips/domain/trip.dart';
import '../../../trips/presentation/widgets/route_timeline.dart';
import '../../../trips/presentation/widgets/trip_labels.dart';
import '../../domain/booking.dart';

/// The booked part of the route with seats, the total price and luggage.
class BookingSegmentSection extends StatelessWidget {
  const BookingSegmentSection({super.key, required this.booking, required this.trip});

  final Booking booking;
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Formatters.of(context);
    return SectionCard(
      title: l.bookingYourSegment,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RouteTimeline(stops: trip.stops, highlight: (booking.pickupOrder, booking.dropoffOrder)),
          InfoRow(icon: AppIcons.seat, text: '${l.bookingRequestedSeats}: ${booking.seats}'),
          if (trip.price != null)
            InfoRow(icon: Icons.payments_outlined, text: l.bookTotal(fmt.price(trip.price! * booking.seats))),
          if (booking.luggage != LuggageSize.unspecified)
            InfoRow(icon: Icons.luggage_rounded, text: l.luggage(booking.luggage)),
        ],
      ),
    );
  }
}
