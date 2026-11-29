import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/rating.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../bookings/domain/booking.dart';
import '../../../bookings/presentation/widgets/call_button.dart';
import '../../../profile/presentation/widgets/user_labels.dart';
import '../../../trips/domain/trip.dart';
import '../../../trips/presentation/widgets/trip_labels.dart';

/// One passenger request as the driver sees it: who, which part of the route, how many
/// seats, luggage and message. The phone appears only once the backend shares it.
class BookingRequestTile extends StatelessWidget {
  const BookingRequestTile({
    super.key,
    required this.booking,
    required this.trip,
    this.busy = false,
    this.onAccept,
    this.onReject,
    this.onCancel,
    this.onRate,
    this.onOpenPassenger,
  });

  final Booking booking;
  final Trip trip;
  final bool busy;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;
  final VoidCallback? onRate;
  final VoidCallback? onOpenPassenger;

  bool get _hasActions => onAccept != null || onReject != null || onCancel != null || onRate != null;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final theme = Theme.of(context);
    final fmt = Formatters.of(context);
    final from = trip.stops.elementAtOrNull(booking.pickupOrder)?.location.name(lang) ?? '';
    final to = trip.stops.elementAtOrNull(booking.dropoffOrder)?.location.name(lang) ?? '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PassengerHeader(booking: booking, onTap: onOpenPassenger),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.route_rounded, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text('$from → $to', style: theme.textTheme.titleSmall)),
                Text(l.seatsCount(booking.seats), style: theme.textTheme.titleSmall),
              ],
            ),
            if (booking.luggage != LuggageSize.unspecified) ...[
              const SizedBox(height: 6),
              Text('${l.bookLuggage}: ${l.luggage(booking.luggage)}', style: theme.textTheme.bodySmall),
            ],
            if (booking.message?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              _MessageBox(message: booking.message!),
            ],
            const SizedBox(height: 6),
            Text(
              l.manageRequestedAt(fmt.dayAndTime(booking.createdAt)),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (booking.contactPhone != null) ...[
              const SizedBox(height: 10),
              CallButton(phone: booking.contactPhone!, label: l.bookingCallPassenger),
            ],
            if (busy)
              const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator())
            else if (_hasActions) ...[
              const SizedBox(height: 12),
              _RequestActions(tile: this),
            ],
          ],
        ),
      ),
    );
  }
}

/// The passenger's avatar, name, rating and the booking status; a tap opens the profile.
class _PassengerHeader extends StatelessWidget {
  const _PassengerHeader({required this.booking, this.onTap});

  final Booking booking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = booking.passenger;
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          UserAvatar(name: p.fullName, photoUrl: p.photoUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.userName(p), style: Theme.of(context).textTheme.titleMedium),
                if (!p.deleted) RatingBadge(average: p.ratingAvg, count: p.ratingCount, compact: true),
              ],
            ),
          ),
          BookingStatusChip(booking.status),
        ],
      ),
    );
  }
}

/// The passenger's message to the driver, quoted.
class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text('“$message”'),
  );
}

/// The buttons the tile was given callbacks for: reject and accept, cancel, rate.
class _RequestActions extends StatelessWidget {
  const _RequestActions({required this.tile});

  final BookingRequestTile tile;

  static const _buttonSize = Size(0, 44);
  static final _outlined = OutlinedButton.styleFrom(minimumSize: _buttonSize);
  static final _filled = FilledButton.styleFrom(minimumSize: _buttonSize);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = tile;
    return Row(
      children: [
        if (t.onReject != null)
          Expanded(
            child: OutlinedButton(style: _outlined, onPressed: t.onReject, child: Text(l.manageReject)),
          ),
        if (t.onReject != null && t.onAccept != null) const SizedBox(width: 12),
        if (t.onAccept != null)
          Expanded(
            child: FilledButton(style: _filled, onPressed: t.onAccept, child: Text(l.manageAccept)),
          ),
        if (t.onCancel != null)
          Expanded(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              onPressed: t.onCancel,
              child: Text(l.manageCancelBooking),
            ),
          ),
        if (t.onRate != null)
          Expanded(
            child: OutlinedButton.icon(
              style: _outlined,
              onPressed: t.onRate,
              icon: const Icon(Icons.star_outline_rounded),
              label: Text(l.manageRatePassenger),
            ),
          ),
      ],
    );
  }
}
