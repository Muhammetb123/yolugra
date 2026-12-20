import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/brand_header.dart';
import '../../../../core/widgets/header_icon_button.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../init/dependency_injection.dart';
import '../../../trips/domain/trip.dart';
import '../../../trips/presentation/widgets/trip_card.dart';
import '../bloc/trip_search_bloc.dart';
import '../widgets/filters_sheet.dart';
import '../widgets/search_form.dart';

@RoutePage()
class SearchResultsPage extends StatelessWidget {
  const SearchResultsPage({super.key, required this.query});

  final SearchQuery query;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TripSearchBloc(sl(), query)..add(TripSearchRequested(query)),
    child: const _ResultsView(),
  );
}

class _ResultsView extends StatelessWidget {
  const _ResultsView();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocBuilder<TripSearchBloc, TripSearchState>(
      builder: (context, state) {
        final bloc = context.read<TripSearchBloc>();
        return Scaffold(
          body: Column(
            children: [
              _ResultsHeader(query: state.query),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => bloc.add(const TripSearchRefreshed()),
                  child: switch (state.status) {
                    LoadStatus.initial || LoadStatus.loading => const LoadingView(),
                    LoadStatus.failure => ErrorView(
                      error: state.error!,
                      onRetry: () => bloc.add(const TripSearchRefreshed()),
                    ),
                    LoadStatus.success when state.trips.isEmpty => ListView(
                      children: [
                        const SizedBox(height: 80),
                        EmptyState(
                          icon: Icons.search_off_rounded,
                          title: l.searchEmptyTitle,
                          subtitle: l.searchEmptySubtitle,
                        ),
                      ],
                    ),
                    LoadStatus.success => _ResultsList(state: state),
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The sorts offered as one-tap segments; the rest stay in the filters sheet.
const _quickSorts = [SearchSort.departure, SearchSort.priceAsc, SearchSort.rating];

/// The route and the day on the blue header, with back, filters and the sort segments.
class _ResultsHeader extends StatelessWidget {
  const _ResultsHeader({required this.query});

  final SearchQuery query;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bloc = context.read<TripSearchBloc>();
    final subtitle = [
      query.date == null ? l.homeAnyDate : Formatters.of(context).relativeDay(query.date!),
      l.passengersCount(query.seats),
    ].join(' · ');
    return BrandHeader(
      child: Builder(
        builder: (context) => Column(
          children: [
            Row(
              children: [
                HeaderIconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.router.maybePop(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        routeTitle(context, query.from, query.to),
                        style: Theme.of(context).textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                HeaderIconButton(
                  tooltip: l.searchFilters,
                  icon: Badge(
                    isLabelVisible: query.activeFilters > 0,
                    backgroundColor: AppColors.amber,
                    textColor: AppColors.ink,
                    label: Text('${query.activeFilters}'),
                    child: const Icon(Icons.tune_rounded),
                  ),
                  onPressed: () async {
                    final next = await showFiltersSheet(context, query);
                    if (next != null) bloc.add(TripSearchRequested(next));
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            SegmentedTabs(
              labels: [l.sortShortDeparture, l.sortShortPriceAsc, l.sortShortRating],
              selected: _quickSorts.indexOf(query.sort),
              onSelected: (i) => bloc.add(TripSearchRequested(query.copyWith(sort: _quickSorts[i]))),
            ),
          ],
        ),
      ),
    );
  }
}

/// How close to the end of the list the next page starts loading, in pixels.
const _loadMoreExtent = 300.0;

/// The found trips, loading the next page near the end.
class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.state});

  final TripSearchState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TripSearchBloc>();
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels > n.metrics.maxScrollExtent - _loadMoreExtent) bloc.add(const TripSearchNextPage());
        return false;
      },
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: state.trips.length + (state.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          if (i == state.trips.length) {
            return const Padding(padding: EdgeInsets.all(16), child: LoadingView());
          }
          final t = state.trips[i];
          return TripCard(
            trip: t,
            onTap: () => context.router.push(
              TripDetailsRoute(
                tripId: t.id,
                seats: state.query.seats,
                pickup: t.match?.pickupOrder,
                dropoff: t.match?.dropoffOrder,
              ),
            ),
          );
        },
      ),
    );
  }
}
