import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/utils/formatters.dart';
import '../../../locations/presentation/widgets/location_picker.dart';
import '../../../trips/domain/trip.dart';
import '../../../trips/presentation/widgets/trip_labels.dart';
import '../bloc/publish_trip_cubit.dart';

// Limits the backend enforces for a route.
const _stopsMax = 8;
const _meetingPointMax = 200;

/// Step 1: departure, intermediate stops (reorderable) and destination.
class RouteStep extends StatelessWidget {
  const RouteStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final stops = context.select((PublishTripCubit c) => c.state.stops);
    final cubit = context.read<PublishTripCubit>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < stops.length; i++) ...[
          _StopEditor(index: i, count: stops.length, stop: stops[i]),
          if (i == stops.length - 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: OutlinedButton.icon(
                onPressed: stops.length < _stopsMax ? cubit.addStop : null,
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text(l.publishAddStop),
              ),
            )
          else
            const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _StopEditor extends StatefulWidget {
  const _StopEditor({required this.index, required this.count, required this.stop});

  final int index;
  final int count;
  final StopDraft stop;

  @override
  State<_StopEditor> createState() => _StopEditorState();
}

class _StopEditorState extends State<_StopEditor> {
  late final _meeting = TextEditingController(text: widget.stop.meetingPoint);

  @override
  void didUpdateWidget(covariant _StopEditor old) {
    super.didUpdateWidget(old);
    if (widget.stop.meetingPoint != _meeting.text) _meeting.text = widget.stop.meetingPoint;
  }

  @override
  void dispose() {
    _meeting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<PublishTripCubit>();
    final i = widget.index;
    final intermediate = i != 0 && i != widget.count - 1;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StopHeader(index: i, count: widget.count),
            const SizedBox(height: 8),
            _CityField(index: i, stop: widget.stop),
            const SizedBox(height: 10),
            TextField(
              controller: _meeting,
              maxLength: _meetingPointMax,
              onChanged: (v) => cubit.setMeetingPoint(i, v),
              decoration: InputDecoration(
                labelText: '${l.publishMeetingPoint} (${l.commonOptional.toLowerCase()})',
                hintText: l.publishMeetingPointHint,
                counterText: '',
              ),
            ),
            if (intermediate) ...[
              const SizedBox(height: 10),
              _StopTypeChoice(index: i, value: widget.stop.type),
              const SizedBox(height: 6),
              _StopTime(index: i, value: widget.stop.plannedAt),
            ],
          ],
        ),
      ),
    );
  }
}

/// The stop's role and icon; an intermediate stop also gets move and remove buttons.
class _StopHeader extends StatelessWidget {
  const _StopHeader({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final cubit = context.read<PublishTripCubit>();
    final first = index == 0;
    final last = index == count - 1;
    final (title, icon) = first
        ? (l.publishDeparture, Icons.trip_origin_rounded)
        : last
        ? (l.publishDestination, Icons.place_rounded)
        : (l.publishStop(index), Icons.more_vert_rounded);
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
        if (!first && !last) ...[
          IconButton(
            tooltip: l.publishMoveUp,
            onPressed: index > 1 ? () => cubit.moveStop(index, -1) : null,
            icon: const Icon(Icons.arrow_upward_rounded),
          ),
          IconButton(
            tooltip: l.publishMoveDown,
            onPressed: index < count - 2 ? () => cubit.moveStop(index, 1) : null,
            icon: const Icon(Icons.arrow_downward_rounded),
          ),
          IconButton(
            tooltip: l.publishRemoveStop,
            onPressed: () => cubit.removeStop(index),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ],
    );
  }
}

/// The stop's city; a tap opens the location picker.
class _CityField extends StatelessWidget {
  const _CityField({required this.index, required this.stop});

  final int index;
  final StopDraft stop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<PublishTripCubit>();
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final loc = await pickLocation(context);
        if (loc != null) cubit.setStopLocation(index, loc);
      },
      child: InputDecorator(
        decoration: const InputDecoration(prefixIcon: Icon(Icons.location_city_rounded)),
        child: Text(
          stop.location?.name(context.languageCode) ?? context.l10n.publishChooseCity,
          style: stop.location == null
              ? TextStyle(color: theme.colorScheme.onSurfaceVariant)
              : theme.textTheme.titleMedium,
        ),
      ),
    );
  }
}

/// Whether passengers get on, off or both at an intermediate stop.
class _StopTypeChoice extends StatelessWidget {
  const _StopTypeChoice({required this.index, required this.value});

  final int index;
  final StopType value;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<PublishTripCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.publishStopType, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            for (final t in StopType.values)
              ChoiceChip(
                label: Text(l.stopType(t)),
                selected: value == t,
                onSelected: (_) => cubit.setStopType(index, t),
              ),
          ],
        ),
      ],
    );
  }
}

/// Optional estimated time at an intermediate stop, chosen relative to the departure day.
class _StopTime extends StatelessWidget {
  const _StopTime({required this.index, required this.value});
  final int index;
  final DateTime? value;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<PublishTripCubit>();
    return Row(
      children: [
        Expanded(
          child: TextButton.icon(
            style: TextButton.styleFrom(alignment: Alignment.centerLeft, padding: EdgeInsets.zero),
            onPressed: () async {
              final s = cubit.state;
              final initial = value != null
                  ? TimeOfDay.fromDateTime(value!)
                  : TimeOfDay(hour: s.time.hour, minute: s.time.minute);
              final t = await showTimePicker(context: context, initialTime: initial);
              if (t == null) return;
              var at = DateTime(s.date.year, s.date.month, s.date.day, t.hour, t.minute);
              if (at.isBefore(s.departsAt)) at = at.add(const Duration(days: 1));
              cubit.setStopTime(index, at);
            },
            icon: const Icon(Icons.schedule_rounded),
            label: Text(
              value == null
                  ? '${l.publishStopTime} (${l.commonOptional.toLowerCase()})'
                  : '${l.publishStopTime}: ${Formatters.of(context).dayAndTime(value!)}',
            ),
          ),
        ),
        if (value != null)
          IconButton(onPressed: () => cubit.setStopTime(index, null), icon: const Icon(Icons.close_rounded)),
      ],
    );
  }
}
