import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/errors/error_text.dart';
import '../../../../core/utils/safe_insets.dart';
import '../../../../core/widgets/price_button.dart';
import '../../../../init/dependency_injection.dart';
import '../../../bookings/domain/booking.dart';
import '../../../trips/domain/trip.dart';
import '../../../trips/presentation/widgets/trip_labels.dart';
import '../bloc/trip_details_cubits.dart';
import 'booking_route.dart';
import 'seat_picker.dart';

/// The seat request form. Resolves to the created booking.
Future<Booking?> showBookingSheet(BuildContext context, Trip trip, {int? seats, int? pickup, int? dropoff}) =>
    showModalBottomSheet<Booking>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider(
        create: (_) => BookingFormCubit(sl(), trip, seats: seats, pickup: pickup, dropoff: dropoff),
        child: const _BookingSheet(),
      ),
    );

/// The backend's limit for the message to the driver.
const _messageMax = 500;

class _BookingSheet extends StatelessWidget {
  const _BookingSheet();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final fmt = Formatters.of(context);
    final lang = context.languageCode;
    return BlocConsumer<BookingFormCubit, BookingFormState>(
      listener: (context, s) {
        if (s.status == LoadStatus.success && s.booking != null) Navigator.pop(context, s.booking);
      },
      builder: (context, s) {
        final cubit = context.read<BookingFormCubit>();
        final free = cubit.freeSeats;
        final trip = cubit.trip;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: ListView(
            shrinkWrap: true,
            padding: withBottomInset(context, const EdgeInsets.fromLTRB(20, 0, 20, 20)),
            children: [
              Text(l.bookFormTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              BookingRoute(
                pickup: trip.stops[s.pickup].location.name(lang),
                dropoff: trip.stops[s.dropoff].location.name(lang),
              ),
              const SizedBox(height: 12),
              Text(
                l.bookFreeOnSegment(free),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: free > 0 ? theme.colorScheme.primary : theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 10),
              SeatPicker(free: free, selected: s.seats, onSelected: cubit.setSeats),
              const SizedBox(height: 16),
              _LuggageChoice(selected: s.luggage),
              const SizedBox(height: 16),
              TextField(
                maxLength: _messageMax,
                maxLines: 3,
                minLines: 2,
                onChanged: cubit.setMessage,
                decoration: InputDecoration(
                  labelText: '${l.bookMessage} (${l.commonOptional.toLowerCase()})',
                  hintText: l.bookMessageHint,
                ),
              ),
              if (s.status == LoadStatus.failure && s.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(errorText(l, s.error!), style: TextStyle(color: theme.colorScheme.error)),
                ),
              Text(l.bookNote, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 16),
              PriceButton(
                label: l.bookSubmit,
                price: trip.price == null ? null : fmt.price(trip.price! * s.seats),
                loading: s.status == LoadStatus.loading,
                onPressed: free >= s.seats && s.validSegment ? cubit.submit : null,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LuggageChoice extends StatelessWidget {
  const _LuggageChoice({required this.selected});

  final LuggageSize selected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<BookingFormCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.bookLuggage, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final size in LuggageSize.values)
              ChoiceChip(
                label: Text(size == LuggageSize.unspecified ? l.commonNotSpecified : l.luggage(size)),
                selected: selected == size,
                onSelected: (_) => cubit.setLuggage(size),
              ),
          ],
        ),
      ],
    );
  }
}
