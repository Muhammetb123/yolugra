import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/brand_header.dart';
import '../../../../core/widgets/brand_title_bar.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/header_icon_button.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../init/dependency_injection.dart';
import '../../../trip_search/presentation/widgets/search_form.dart';
import '../../../trips/domain/trip.dart';
import '../bloc/trip_details_cubits.dart';
import '../widgets/booking_sheet.dart';
import '../widgets/trip_action_bar.dart';
import '../widgets/trip_detail_sections.dart';
import '../widgets/trip_route_card.dart';

@RoutePage()
class TripDetailsPage extends StatelessWidget {
  const TripDetailsPage({
    super.key,
    @PathParam('tripId') required this.tripId,
    @QueryParam('seats') this.seats,
    @QueryParam('pickup') this.pickup,
    @QueryParam('dropoff') this.dropoff,
  });

  final String tripId;
  final int? seats;
  final int? pickup;
  final int? dropoff;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TripDetailsCubit(sl(), tripId)..load(),
    child: _TripDetailsView(seats: seats, pickup: pickup, dropoff: dropoff),
  );
}

class _TripDetailsView extends StatelessWidget {
  const _TripDetailsView({this.seats, this.pickup, this.dropoff});

  final int? seats;
  final int? pickup;
  final int? dropoff;

  Future<void> _book(BuildContext context, Trip trip) async {
    final booking = await showBookingSheet(context, trip, seats: seats, pickup: pickup, dropoff: dropoff);
    if (booking == null || !context.mounted) return;
    showMessage(context, context.l10n.bookSent);
    await context.read<TripDetailsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripDetailsCubit, TripDetailsState>(
      builder: (context, state) {
        final trip = state.trip;
        final cubit = context.read<TripDetailsCubit>();
        return Scaffold(
          body: switch ((state.status, trip)) {
            (LoadStatus.failure, null) => _Placeholder(
              child: ErrorView(error: state.error!, onRetry: cubit.load),
            ),
            (_, null) => const _Placeholder(child: LoadingView()),
            (_, final Trip t) => RefreshIndicator(
              onRefresh: cubit.load,
              child: _Body(trip: t, highlight: _segment(t)),
            ),
          },
          bottomNavigationBar: trip == null ? null : TripActionBar(trip: trip, onBook: () => _book(context, trip)),
        );
      },
    );
  }

  (int, int)? _segment(Trip t) {
    if (pickup == null || dropoff == null || pickup! >= dropoff! || dropoff! >= t.stops.length) return null;
    return (pickup!, dropoff!);
  }
}

/// How far the route card reaches up over the blue header.
const _overlap = 60.0;

/// The header with only the screen's name, over a spinner or an error, until the trip is loaded.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      BrandHeader(child: BrandTitleBar(title: context.l10n.tripTitle)),
      Expanded(child: child),
    ],
  );
}

class _Body extends StatelessWidget {
  const _Body({required this.trip, this.highlight});

  final Trip trip;
  final (int, int)? highlight;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        BrandHeader(
          overlap: _overlap,
          child: BrandTitleBar(
            title: routeTitle(context, trip.stops.first.location, trip.stops.last.location),
            subtitle: Formatters.of(context).dayAndTime(trip.departsAt),
            actions: [
              // Someone else's trip can be reported; the report names the driver and this trip.
              if (!trip.isMine && !trip.driver.deleted)
                HeaderIconButton(
                  tooltip: l.reportTrip,
                  icon: const Icon(Icons.flag_outlined),
                  onPressed: () => context.router.push(
                    ReportUserRoute(userId: trip.driver.id, name: trip.driver.fullName, tripId: trip.id),
                  ),
                ),
            ],
          ),
        ),
        Transform.translate(
          offset: BrandHeader.overlapOffset(_overlap),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TripRouteCard(trip: trip, highlight: highlight),
                const SizedBox(height: 12),
                DriverSection(
                  driver: trip.driver,
                  onTap: () => context.router.push(PublicProfileRoute(userId: trip.driver.id, tripId: trip.id)),
                ),
                if (trip.vehicle != null) ...[
                  const SizedBox(height: 12),
                  VehicleSection(
                    vehicle: trip.vehicle!,
                    plateVisible: trip.isMine || (trip.viewer?.bookingStatus?.contactVisible ?? false),
                  ),
                ],
                const SizedBox(height: 12),
                AmenitiesSection(amenities: trip.amenities),
                _Description(trip: trip),
                const SizedBox(height: 12),
                InfoRow(icon: Icons.payments_outlined, text: l.tripPaymentNote, muted: true),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The driver's own words about the trip and their conditions, when they wrote any.
class _Description extends StatelessWidget {
  const _Description({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final description = trip.description ?? '';
    final conditions = trip.conditions ?? '';
    if (description.isEmpty && conditions.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SectionCard(
        title: l.tripDescription,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (description.isNotEmpty) Text(description),
            if (conditions.isNotEmpty) ...[
              if (description.isNotEmpty) const SizedBox(height: 12),
              Text(l.tripConditions, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(conditions),
            ],
          ],
        ),
      ),
    );
  }
}
