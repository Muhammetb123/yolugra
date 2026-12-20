import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/counter_field.dart';
import '../../../locations/domain/location.dart';
import '../../../locations/presentation/widgets/location_picker.dart';
import '../../../trips/domain/trip.dart';

/// How many days ahead a search may look; trips are published at most 90 days ahead.
const _searchAheadDays = 90;

/// The most seats one search asks for.
const _seatsMax = 8;

/// From, to, date and passengers. Calls [onSearch] with the query.
class SearchForm extends StatefulWidget {
  const SearchForm({super.key, this.initial = const SearchQuery(), required this.onSearch});

  final SearchQuery initial;
  final ValueChanged<SearchQuery> onSearch;

  @override
  State<SearchForm> createState() => _SearchFormState();
}

class _SearchFormState extends State<SearchForm> {
  late SearchQuery _q = widget.initial;

  Future<void> _pick(bool from) async {
    final loc = await pickLocation(context, allowWelayat: true);
    if (loc == null) return;
    setState(() => _q = from ? _q.copyWith(from: () => loc) : _q.copyWith(to: () => loc));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: DateUtils.dateOnly(now),
      lastDate: now.add(const Duration(days: _searchAheadDays)),
      initialDate: _q.date ?? now,
    );
    if (d != null) setState(() => _q = _q.copyWith(date: () => d));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            _RouteFields(
              from: _q.from?.name(lang),
              to: _q.to?.name(lang),
              onPickFrom: () => _pick(true),
              onPickTo: () => _pick(false),
              onSwap: () => setState(() {
                final from = _q.from;
                _q = _q.copyWith(from: () => _q.to, to: () => from);
              }),
            ),
            const Divider(indent: 48),
            Row(
              children: [
                Expanded(
                  child: _Field(
                    icon: Icons.event_rounded,
                    label: l.homeDate,
                    value: _q.date == null ? null : Formatters.of(context).relativeDay(_q.date!),
                    placeholder: l.homeAnyDate,
                    onTap: _pickDate,
                    trailing: _q.date == null
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(() => _q = _q.copyWith(date: () => null)),
                          ),
                  ),
                ),
              ],
            ),
            const Divider(indent: 48),
            _SeatsRow(
              seats: _q.seats,
              onChanged: (v) => setState(() => _q = _q.copyWith(seats: v)),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(4),
              child: FilledButton.icon(
                onPressed: () => widget.onSearch(_q),
                icon: const Icon(Icons.search_rounded),
                label: Text(l.homeSearch),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The from and to fields with a button that swaps them.
class _RouteFields extends StatelessWidget {
  const _RouteFields({
    required this.from,
    required this.to,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onSwap,
  });

  final String? from;
  final String? to;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Stack(
      alignment: Alignment.centerRight,
      children: [
        Column(
          children: [
            _Field(
              icon: Icons.trip_origin_rounded,
              label: l.homeFrom,
              value: from,
              placeholder: l.searchAnywhere,
              onTap: onPickFrom,
            ),
            const Divider(indent: 48),
            _Field(
              icon: Icons.place_rounded,
              label: l.homeTo,
              value: to,
              placeholder: l.searchAnywhere,
              onTap: onPickTo,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton.filledTonal(
            tooltip: l.homeSwap,
            onPressed: onSwap,
            icon: const Icon(Icons.swap_vert_rounded),
          ),
        ),
      ],
    );
  }
}

/// How many passengers the search is for.
class _SeatsRow extends StatelessWidget {
  const _SeatsRow({required this.seats, required this.onChanged});

  final int seats;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
    child: Row(
      children: [
        Icon(Icons.person_rounded, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: CounterField(
            label: context.l10n.passengersCount(seats),
            value: seats,
            min: 1,
            max: _seatsMax,
            onChanged: onChanged,
          ),
        ),
      ],
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field({
    required this.icon,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  Text(
                    value ?? placeholder,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: value == null ? theme.colorScheme.onSurfaceVariant : null,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing! else const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }
}

/// Helper used by the results page header.
String routeTitle(BuildContext context, Location? from, Location? to) {
  final l = context.l10n;
  final lang = context.languageCode;
  return '${from?.name(lang) ?? l.searchAnywhere} → ${to?.name(lang) ?? l.searchAnywhere}';
}
