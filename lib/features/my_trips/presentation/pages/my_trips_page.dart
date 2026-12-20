import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/widgets/brand_header.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/road_illustration.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../init/dependency_injection.dart';
import '../../../bookings/domain/booking.dart';
import '../../../bookings/presentation/widgets/booking_card.dart';
import '../../../trips/domain/trip.dart';
import '../../../trips/presentation/widgets/trip_card.dart';
import '../widgets/driver_trip_footer.dart';

/// One account, two roles: trips I drive, seats I booked, and the history of both.
@RoutePage()
class MyTripsPage extends StatefulWidget {
  const MyTripsPage({super.key});

  @override
  State<MyTripsPage> createState() => _MyTripsPageState();
}

class _MyTripsPageState extends State<MyTripsPage> with SingleTickerProviderStateMixin {
  static const _tabCount = 3;

  late final _tabs = TabController(length: _tabCount, vsync: this)..addListener(_onTabChanged);

  void _onTabChanged() => setState(() {});

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
                  child: Text(
                    l.myTripsTitle,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                SegmentedTabs(
                  labels: [l.myTripsAsDriver, l.myTripsAsPassenger, l.myTripsHistory],
                  selected: _tabs.index,
                  onSelected: _tabs.animateTo,
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: const [_DriverTab(TripScope.upcoming), _PassengerTab(TripScope.upcoming), _HistoryTab()],
            ),
          ),
        ],
      ),
    );
  }
}

/// The two ways out of an empty list: [primary] for this tab's role, [secondary] for the other one.
class _EmptyActions extends StatelessWidget {
  const _EmptyActions({required this.primary, required this.secondary});

  final (IconData, String, VoidCallback) primary;
  final (IconData, String, VoidCallback) secondary;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(onPressed: primary.$3, icon: Icon(primary.$1), label: Text(primary.$2)),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(onPressed: secondary.$3, icon: Icon(secondary.$1), label: Text(secondary.$2)),
      ],
    ),
  );
}

void _search(BuildContext context) => context.router.navigate(const SearchRoute());

void _publish(BuildContext context) => context.router.navigate(const PublishTripRoute());

class _DriverTab extends StatelessWidget {
  const _DriverTab(this.scope, {super.key});
  final TripScope scope;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocProvider<PagedCubit<Trip>>(
      create: (_) {
        final repo = sl<TripsRepository>();
        return PagedCubit<Trip>((p) => repo.mine(scope, page: p))..refresh();
      },
      child: PagedListView<Trip>(
        empty: EmptyState(
          icon: Icons.directions_car_outlined,
          illustration: const RoadIllustration(),
          title: scope == TripScope.upcoming ? l.myTripsEmptyDriver : l.myTripsEmptyHistory,
          action: scope == TripScope.upcoming
              ? _EmptyActions(
                  primary: (Icons.add_rounded, l.homePublishButton, () => _publish(context)),
                  secondary: (Icons.search_rounded, l.homeSearch, () => _search(context)),
                )
              : null,
        ),
        itemBuilder: (context, t) => TripCard(
          trip: t,
          showStatus: true,
          footer: DriverTripFooter(trip: t),
          onTap: () async {
            await context.router.push(TripManageRoute(tripId: t.id));
            if (context.mounted) await context.read<PagedCubit<Trip>>().refresh();
          },
        ),
      ),
    );
  }
}

class _PassengerTab extends StatelessWidget {
  const _PassengerTab(this.scope, {super.key});
  final TripScope scope;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocProvider<PagedCubit<Booking>>(
      create: (_) {
        final repo = sl<BookingsRepository>();
        return PagedCubit<Booking>((p) => repo.mine(scope, page: p))..refresh();
      },
      child: PagedListView<Booking>(
        empty: EmptyState(
          icon: Icons.event_seat_outlined,
          illustration: const RoadIllustration(),
          title: scope == TripScope.upcoming ? l.myTripsEmptyPassenger : l.myTripsEmptyHistory,
          action: scope == TripScope.upcoming
              ? _EmptyActions(
                  primary: (Icons.search_rounded, l.homeSearch, () => _search(context)),
                  secondary: (Icons.add_rounded, l.homePublishButton, () => _publish(context)),
                )
              : null,
        ),
        itemBuilder: (context, b) => BookingCard(
          booking: b,
          onTap: () async {
            await context.router.push(BookingDetailsRoute(bookingId: b.id));
            if (context.mounted) await context.read<PagedCubit<Booking>>().refresh();
          },
        ),
      ),
    );
  }
}

/// Past trips in both roles, switched with a segmented control.
class _HistoryTab extends StatefulWidget {
  const _HistoryTab();

  @override
  State<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<_HistoryTab> {
  bool _asDriver = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: false,
                label: Text(l.historyAsPassengerTitle),
                icon: const Icon(Icons.event_seat_outlined),
              ),
              ButtonSegment(
                value: true,
                label: Text(l.historyAsDriverTitle),
                icon: const Icon(Icons.directions_car_outlined),
              ),
            ],
            selected: {_asDriver},
            onSelectionChanged: (v) => setState(() => _asDriver = v.first),
          ),
        ),
        Expanded(
          child: _asDriver
              ? const _DriverTab(TripScope.history, key: ValueKey('driver-history'))
              : const _PassengerTab(TripScope.history, key: ValueKey('passenger-history')),
        ),
      ],
    );
  }
}
