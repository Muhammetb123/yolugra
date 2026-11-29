import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../trips/domain/trip.dart';
import '../../../trips/presentation/widgets/trip_labels.dart';

/// Filters and sorting for search results. Resolves to the new query, or null.
Future<SearchQuery?> showFiltersSheet(BuildContext context, SearchQuery query) => showModalBottomSheet<SearchQuery>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _FiltersSheet(query),
);

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet(this.initial);
  final SearchQuery initial;

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late SearchQuery _q = widget.initial;
  late final _price = TextEditingController(text: widget.initial.priceMax?.toStringAsFixed(0) ?? '');

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          Expanded(
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _SheetHeader(
                  onReset: () => setState(() {
                    _q = _q.withoutFilters();
                    _price.clear();
                  }),
                ),
                _Heading(l.searchSort),
                _Choices<SearchSort>(
                  options: [
                    (SearchSort.departure, l.sortDeparture),
                    (SearchSort.priceAsc, l.sortPriceAsc),
                    (SearchSort.priceDesc, l.sortPriceDesc),
                    (SearchSort.rating, l.sortRating),
                  ],
                  selected: _q.sort,
                  onSelected: (s) => setState(() => _q = _q.copyWith(sort: s)),
                ),
                _Heading(l.filterDepartureTime),
                _Choices<TimeWindow>(
                  options: [
                    (TimeWindow.any, l.filterTimeAny),
                    (TimeWindow.morning, l.filterTimeMorning),
                    (TimeWindow.afternoon, l.filterTimeAfternoon),
                    (TimeWindow.evening, l.filterTimeEvening),
                  ],
                  selected: _q.timeWindow,
                  onSelected: (w) => setState(() => _q = _q.copyWith(timeWindow: w)),
                ),
                _Heading(l.filterPriceMax),
                TextField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(suffixText: 'TMT', hintText: l.commonOptional),
                  onChanged: (v) => _q = _q.copyWith(priceMax: () => double.tryParse(v)),
                ),
                _Heading(l.filterComfort),
                _ComfortSwitches(query: _q, onChanged: (q) => setState(() => _q = q)),
                _Heading(l.filterLuggage),
                _Choices<LuggageSize?>(
                  options: [
                    (null, l.filterAny),
                    for (final s in [LuggageSize.small, LuggageSize.medium, LuggageSize.large]) (s, l.luggage(s)),
                  ],
                  selected: _q.minLuggage,
                  onSelected: (s) => setState(() => _q = _q.copyWith(minLuggage: () => s)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: FilledButton(onPressed: () => Navigator.pop(context, _q), child: Text(l.filterApply)),
            ),
          ),
        ],
      ),
    );
  }
}

/// The sheet's title with the reset button.
class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(context.l10n.searchFilters, style: Theme.of(context).textTheme.titleLarge)),
      TextButton(onPressed: onReset, child: Text(context.l10n.filterReset)),
    ],
  );
}

/// The title of one group of filters.
class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// One choice among labelled options, as chips.
class _Choices<T> extends StatelessWidget {
  const _Choices({required this.options, required this.selected, required this.onSelected});

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (value, label) in options)
        ChoiceChip(label: Text(label), selected: selected == value, onSelected: (_) => onSelected(value)),
    ],
  );
}

/// The comfort filters, each a switch.
class _ComfortSwitches extends StatelessWidget {
  const _ComfortSwitches({required this.query, required this.onChanged});

  final SearchQuery query;
  final ValueChanged<SearchQuery> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = query;
    final switches = <(String, bool, SearchQuery Function(bool))>[
      (l.amenityAirConditioning, q.airConditioning, (v) => q.copyWith(airConditioning: v)),
      (l.petsAllowed, q.petsAllowed, (v) => q.copyWith(petsAllowed: v)),
      (l.smokingProhibited, q.noSmoking, (v) => q.copyWith(noSmoking: v)),
      (l.childSeatYes, q.childSeat, (v) => q.copyWith(childSeat: v)),
      (l.filterMinRating, q.topRated, (v) => q.copyWith(topRated: v)),
    ];
    return Column(
      children: [
        for (final (title, value, apply) in switches)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(title),
            value: value,
            onChanged: (v) => onChanged(apply(v)),
          ),
      ],
    );
  }
}
