import 'package:flutter/material.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/counter_field.dart';
import '../../../../core/widgets/day_strip.dart';
import '../../../../core/widgets/road_rail.dart';
import '../../../locations/domain/location.dart';
import '../../../locations/presentation/widgets/location_picker.dart';
import '../../../trips/domain/trip.dart';

/// How many days ahead a search may look; trips are published at most 90 days ahead.
const _searchAheadDays = 90;

/// The most seats one search asks for.
const _seatsMax = 8;

/// From and to joined by a road, the day, the passengers and the search button, on a raised card.
/// Calls [onSearch] with the query.
class SearchForm extends StatefulWidget {
  const SearchForm({super.key, this.initial = const SearchQuery(), this.isCompact = false, required this.onSearch});

  final SearchQuery initial;
  final ValueChanged<SearchQuery> onSearch;

  /// Tighter rows, for short screens where something under the card should stay in sight.
  final bool isCompact;

  @override
  State<SearchForm> createState() => _SearchFormState();
}

class _SearchFormState extends State<SearchForm> {
  late SearchQuery _q = widget.initial;

  static const _radius = 24.0;
  static const _shadowAlpha = 0.08;
  static const _buttonHeight = 52.0;
  static const _compactButtonHeight = 46.0;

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

  void _swap() => setState(() {
    final from = _q.from;
    _q = _q.copyWith(from: () => _q.to, to: () => from);
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final isCompact = widget.isCompact;
    final gap = SizedBox(height: isCompact ? 6 : 12);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: isCompact ? 10 : 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: [
          BoxShadow(
            color: AppColors.brand.withValues(alpha: _shadowAlpha),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RouteFields(
            from: _q.from?.name(lang),
            to: _q.to?.name(lang),
            onPickFrom: () => _pick(true),
            onPickTo: () => _pick(false),
            onSwap: _swap,
            isCompact: isCompact,
          ),
          gap,
          DayStrip(
            selected: _q.date,
            onSelected: (d) => setState(() => _q = _q.copyWith(date: () => d)),
            onPickOther: _pickDate,
            isCompact: isCompact,
          ),
          gap,
          CounterField(
            icon: Icons.group_outlined,
            label: l.homePassengers,
            value: _q.seats,
            min: 1,
            max: _seatsMax,
            onChanged: (v) => setState(() => _q = _q.copyWith(seats: v)),
          ),
          gap,
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: Size.fromHeight(isCompact ? _compactButtonHeight : _buttonHeight),
            ),
            onPressed: () => widget.onSearch(_q),
            icon: const Icon(Icons.search_rounded),
            label: Text(l.homeSearch),
          ),
        ],
      ),
    );
  }
}

/// The from and to fields joined by a road, with a button that swaps them.
class _RouteFields extends StatelessWidget {
  const _RouteFields({
    required this.from,
    required this.to,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onSwap,
    required this.isCompact,
  });

  final String? from;
  final String? to;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final VoidCallback onSwap;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(0, 18, 14, 10), child: RoadRail()),
          Expanded(
            child: Column(
              children: [
                _PlaceButton(
                  label: l.homeFrom,
                  value: from,
                  placeholder: l.searchAnywhereFrom,
                  isCompact: isCompact,
                  onTap: onPickFrom,
                ),
                const Divider(),
                _PlaceButton(
                  label: l.homeTo,
                  value: to,
                  placeholder: l.searchAnywhereTo,
                  isCompact: isCompact,
                  onTap: onPickTo,
                ),
              ],
            ),
          ),
          Center(
            child: IconButton.filledTonal(
              tooltip: l.homeSwap,
              style: IconButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                foregroundColor: AppColors.brand,
              ),
              onPressed: onSwap,
              icon: const Icon(Icons.swap_vert_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

/// A place label over its value, or a muted placeholder when no place is chosen.
class _PlaceButton extends StatelessWidget {
  const _PlaceButton({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.isCompact,
    required this.onTap,
  });

  final String label;
  final String? value;

  /// Shown muted while no place is chosen.
  final String placeholder;
  final bool isCompact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isCompact ? 3 : 6),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelMedium?.copyWith(color: muted)),
              Text(
                value ?? placeholder,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: value == null ? muted : null,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Helper used by the results page header.
String routeTitle(BuildContext context, Location? from, Location? to) {
  final l = context.l10n;
  final lang = context.languageCode;
  return '${from?.name(lang) ?? l.searchAnywhereFrom} → ${to?.name(lang) ?? l.searchAnywhereTo}';
}
