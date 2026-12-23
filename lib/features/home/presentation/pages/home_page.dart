import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/l10n.dart';
import '../../../../app/router/app_router.dart';
import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/widgets/brand_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../init/dependency_injection.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../bookings/presentation/widgets/booking_card.dart';
import '../../../notifications/presentation/widgets/notifications_button.dart';
import '../../../trip_search/presentation/widgets/search_form.dart';
import '../../../trips/presentation/widgets/trip_card.dart';
import '../bloc/home_cubit.dart';
import '../widgets/publish_banner.dart';

/// How far the search card reaches up over the blue header.
const _overlap = 64.0;

/// Below this height between the status bar and the bottom bar the search card and the invitation are drawn
/// tighter, so that the invitation is seen whole without scrolling.
const _compactBelow = 640.0;

@RoutePage()
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => HomeCubit(sl(), sl())..load(), child: const _HomeView());
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) =>
            _content(context, isCompact: constraints.maxHeight - MediaQuery.paddingOf(context).top < _compactBelow),
      ),
    );
  }

  Widget _content(BuildContext context, {required bool isCompact}) {
    return RefreshIndicator(
      onRefresh: () => context.read<HomeCubit>().load(),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const BrandHeader(showRoad: true, overlap: _overlap, child: _Greeting()),
          Transform.translate(
            offset: BrandHeader.overlapOffset(_overlap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SearchForm(
                    isCompact: isCompact,
                    onSearch: (q) => context.router.push(SearchResultsRoute(query: q)),
                  ),
                  _Feed(isCompact: isCompact),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Hello, name!" with the bell, then the big question.
class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final name = context.select((AuthBloc b) => b.profile?.firstName ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l.homeGreeting(name), style: text.titleMedium?.copyWith(fontWeight: FontWeight.w500)),
            ),
            const NotificationsButton(),
          ],
        ),
        Text(l.homeTitle, style: text.headlineMedium),
      ],
    );
  }
}

/// The user's next trips, the invitation to publish one and the recently published trips.
class _Feed extends StatelessWidget {
  const _Feed({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.upcomingBookings.isNotEmpty || state.upcomingDrives.isNotEmpty) ...[
            _Heading(l.homeUpcoming, onMore: () => context.router.navigate(const MyTripsRoute())),
            for (final b in state.upcomingBookings)
              _Spaced(
                BookingCard(
                  booking: b,
                  onTap: () => context.router.push(BookingDetailsRoute(bookingId: b.id)),
                ),
              ),
            for (final t in state.upcomingDrives)
              _Spaced(
                TripCard(
                  trip: t,
                  showStatus: true,
                  onTap: () => context.router.push(TripManageRoute(tripId: t.id)),
                ),
              ),
          ],
          if (state.invitesToPublish) ...[
            const SizedBox(height: 14),
            PublishBanner(isCompact: isCompact, onPressed: () => context.router.navigate(const PublishTripRoute())),
          ],
          _Heading(l.homeRecent),
          const _Recent(),
        ],
      ),
    );
  }
}

/// Recently published trips, or why there are none.
class _Recent extends StatelessWidget {
  const _Recent();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HomeCubit>().state;
    if (state.status == LoadStatus.loading && state.recent.isEmpty) {
      return const Padding(padding: EdgeInsets.all(24), child: LoadingView());
    }
    if (state.status == LoadStatus.failure) {
      return ErrorView(error: state.error!, onRetry: () => context.read<HomeCubit>().load());
    }
    if (state.recent.isEmpty) {
      return EmptyState(icon: Icons.directions_car_outlined, title: context.l10n.homeNoRecent);
    }
    return Column(
      children: [
        for (final t in state.recent)
          _Spaced(
            TripCard(
              trip: t,
              onTap: () => context.router.push(TripDetailsRoute(tripId: t.id)),
            ),
          ),
      ],
    );
  }
}

class _Spaced extends StatelessWidget {
  const _Spaced(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 12), child: child);
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.onMore});
  final String text;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 10, left: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        ),
        if (onMore != null) TextButton(onPressed: onMore, child: Text(context.l10n.commonSeeAll)),
      ],
    ),
  );
}
