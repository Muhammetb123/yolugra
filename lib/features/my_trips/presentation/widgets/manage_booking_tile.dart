import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../bookings/domain/booking.dart';
import '../../../trips/domain/trip.dart';
import '../bloc/trip_manage_cubit.dart';
import 'booking_request_tile.dart';

/// A booking on the driver's dashboard with the actions its state allows: decide on a
/// request, cancel an accepted booking, or rate a completed one.
class ManageBookingTile extends StatelessWidget {
  const ManageBookingTile({
    super.key,
    required this.booking,
    required this.trip,
    required this.busy,
    this.decide = false,
    this.cancel = false,
    this.rate = false,
  });

  final Booking booking;
  final Trip trip;
  final bool busy;
  final bool decide;
  final bool cancel;
  final bool rate;

  Future<void> _reject(BuildContext context) async {
    final l = context.l10n;
    final cubit = context.read<TripManageCubit>();
    if (await confirm(context, l.manageRejectConfirm, confirmLabel: l.manageReject, danger: true)) {
      await cubit.reject(booking.id);
    }
  }

  Future<void> _cancel(BuildContext context) async {
    final l = context.l10n;
    final cubit = context.read<TripManageCubit>();
    if (await confirm(context, l.manageCancelBookingConfirm, confirmLabel: l.manageCancelBooking, danger: true)) {
      await cubit.cancelBooking(booking.id);
    }
  }

  Future<void> _rate(BuildContext context) async {
    final cubit = context.read<TripManageCubit>();
    final b = booking;
    await context.router.push(LeaveReviewRoute(bookingId: b.id, name: b.passenger.fullName, aboutDriver: false));
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BookingRequestTile(
        booking: b,
        trip: trip,
        busy: busy,
        // A deleted account has no profile page.
        onOpenPassenger: b.passenger.deleted
            ? null
            : () => context.router.push(PublicProfileRoute(userId: b.passenger.id, tripId: trip.id)),
        onAccept: decide ? () => context.read<TripManageCubit>().approve(b.id) : null,
        onReject: decide ? () => _reject(context) : null,
        onCancel: cancel ? () => _cancel(context) : null,
        onRate: rate ? () => _rate(context) : null,
      ),
    );
  }
}
