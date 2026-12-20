import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/price_button.dart';
import '../../../bookings/domain/booking_status.dart';
import '../../../trips/domain/trip.dart';

/// The bottom action depends on who looks: the driver manages, a passenger with a
/// request sees it, anyone else may request seats while the trip is bookable.
class TripActionBar extends StatelessWidget {
  const TripActionBar({super.key, required this.trip, required this.onBook});

  final Trip trip;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final button = _button(context);
    if (button == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: button),
      ),
    );
  }

  Widget? _button(BuildContext context) {
    final l = context.l10n;
    final viewer = trip.viewer;
    final status = viewer?.bookingStatus;
    final hasBooking =
        viewer?.bookingId != null && status != null && (status.isActive || status == BookingStatus.completed);
    if (trip.isMine) {
      return FilledButton.icon(
        onPressed: () => context.router.push(TripManageRoute(tripId: trip.id)),
        icon: const Icon(Icons.manage_accounts_rounded),
        label: Text(l.tripManageRequests),
      );
    }
    if (hasBooking) {
      return OutlinedButton.icon(
        onPressed: () => context.router.push(BookingDetailsRoute(bookingId: viewer!.bookingId!)),
        icon: const Icon(Icons.confirmation_number_outlined),
        label: Text(l.bookViewRequest),
      );
    }
    if (!trip.status.bookable || !trip.departsAt.isAfter(DateTime.now())) return null;
    return PriceButton(
      label: l.bookFormTitle,
      price: trip.price == null ? null : Formatters.of(context).price(trip.price),
      onPressed: onBook,
    );
  }
}
