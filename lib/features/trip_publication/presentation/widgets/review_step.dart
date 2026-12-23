import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../trips/domain/trip.dart';
import '../../../trips/presentation/widgets/trip_labels.dart';
import '../bloc/publish_trip_cubit.dart';
import 'dashed_arrow.dart';
import 'review_fact.dart';
import 'review_fact_line.dart';
import 'review_section.dart';

/// Step 6: everything at a glance on one card, each block editable, before publishing.
class ReviewStep extends StatelessWidget {
  const ReviewStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.watch<PublishTripCubit>().state;
    final cubit = context.read<PublishTripCubit>();
    final blocks = [
      (PublishStep.route, l.publishStepRoute, _RouteSummary(stops: s.stops)),
      (PublishStep.schedule, l.publishStepSchedule, _ScheduleSummary(state: s)),
      (PublishStep.vehicle, l.publishStepVehicle, _VehicleSummary(state: s)),
      (PublishStep.comfort, l.publishStepComfort, _ComfortSummary(amenities: s.amenities)),
      (PublishStep.price, l.publishStepPrice, _PriceSummary(state: s)),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Column(
              children: [
                for (final (i, (step, title, summary)) in blocks.indexed) ...[
                  if (i > 0) const Divider(),
                  ReviewSection(title: title, onEdit: () => cubit.goTo(step), child: summary),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The stops on one line joined by arrows, with the meeting points under them.
class _RouteSummary extends StatelessWidget {
  const _RouteSummary({required this.stops});

  final List<StopDraft> stops;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.languageCode;
    String name(StopDraft stop) => stop.location?.name(lang) ?? '—';
    IconData icon(int index) => switch (index) {
      0 => Icons.trip_origin_rounded,
      _ when index == stops.length - 1 => Icons.place_rounded,
      _ => Icons.circle_outlined,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReviewFactLine(
          separator: const DashedArrow(),
          facts: [for (final (i, stop) in stops.indexed) ReviewFact(icon: icon(i), text: name(stop))],
        ),
        for (final stop in stops)
          if (stop.meetingPoint.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${name(stop)}: ${stop.meetingPoint.trim()}',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
      ],
    );
  }
}

/// The departure and the estimated arrival.
class _ScheduleSummary extends StatelessWidget {
  const _ScheduleSummary({required this.state});

  final PublishTripState state;

  @override
  Widget build(BuildContext context) {
    final fmt = Formatters.of(context);
    final arrival = fmt.dayAndTime(state.arrivesAt);
    return ReviewFactLine(
      facts: [
        ReviewFact(icon: Icons.event_rounded, text: '${fmt.fullDate(state.departsAt)}, ${fmt.time(state.departsAt)}'),
        ReviewFact(
          icon: Icons.schedule_rounded,
          text: arrival,
          semanticLabel: context.l10n.publishArrivalPreview(arrival),
        ),
      ],
    );
  }
}

/// The car and the seats offered in it.
class _VehicleSummary extends StatelessWidget {
  const _VehicleSummary({required this.state});

  final PublishTripState state;

  @override
  Widget build(BuildContext context) {
    final vehicle = state.vehicle;
    return ReviewFactLine(
      facts: [
        ReviewFact(
          icon: Icons.directions_car_rounded,
          text: vehicle == null ? '—' : '${vehicle.title} · ${vehicle.color}',
        ),
        ReviewFact(icon: AppIcons.seat, text: context.l10n.seatsCount(state.seats)),
      ],
    );
  }
}

/// The amenities the driver named, or a note that there are none.
class _ComfortSummary extends StatelessWidget {
  const _ComfortSummary({required this.amenities});

  final Amenities amenities;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lines = l.amenityLines(amenities);
    if (lines.isEmpty) {
      return ReviewFact(icon: Icons.remove_circle_outline_rounded, text: l.commonNotSpecified, muted: true);
    }
    return ReviewFactLine(
      facts: [for (final (icon, text) in lines) ReviewFact(icon: icon, text: text)],
    );
  }
}

/// The price, whether it is negotiable, the description and the conditions.
class _PriceSummary extends StatelessWidget {
  const _PriceSummary({required this.state});

  final PublishTripState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final description = state.description.trim();
    final conditions = state.conditions.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReviewFactLine(
          facts: [
            ReviewFact(icon: Icons.payments_rounded, text: Formatters.of(context).price(state.price)),
            if (state.priceNegotiable) ReviewFact(icon: Icons.handshake_rounded, text: context.l10n.tripNegotiable),
          ],
        ),
        if (description.isNotEmpty) ...[const SizedBox(height: 8), Text(description)],
        if (conditions.isNotEmpty) ...[const SizedBox(height: 8), Text(conditions, style: theme.textTheme.bodySmall)],
      ],
    );
  }
}
