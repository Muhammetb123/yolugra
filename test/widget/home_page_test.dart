import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yolugra/app/localization/l10n.dart';
import 'package:yolugra/app/theme/app_theme.dart';
import 'package:yolugra/core/utils/wire.dart';
import 'package:yolugra/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:yolugra/features/bookings/domain/booking.dart';
import 'package:yolugra/features/home/presentation/pages/home_page.dart';
import 'package:yolugra/features/home/presentation/widgets/app_navigation_bar.dart';
import 'package:yolugra/features/home/presentation/widgets/publish_banner.dart';
import 'package:yolugra/features/notifications/presentation/bloc/notifications_cubits.dart';
import 'package:yolugra/features/trips/domain/trip.dart';
import 'package:yolugra/init/dependency_injection.dart';

import '../helpers/fonts.dart';

class _MockTrips extends Mock implements TripsRepository {}

class _MockBookings extends Mock implements BookingsRepository {}

class _MockAuth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockUnread extends MockCubit<int> implements UnreadCubit {}

/// Common phones, in logical pixels, from short to tall.
const _screens = [
  Size(360, 740),
  Size(360, 780),
  Size(360, 800),
  Size(360, 820),
  Size(384, 854),
  Size(393, 873),
  Size(412, 915),
];

/// A status bar and a three-button navigation bar: the least room a page gets.
const _bars = FakeViewPadding(top: 36, bottom: 48);

/// How far the round publish button stands out of the bottom bar.
const _publishButtonRise = 10;

void main() {
  setUpAll(() async {
    await loadRoboto();
    registerFallbackValue(TripScope.upcoming);
    registerFallbackValue(const SearchQuery());
  });

  setUp(() async {
    final trips = _MockTrips();
    final bookings = _MockBookings();
    when(() => trips.mine(any())).thenAnswer((_) async => const PageResult<Trip>([], false));
    when(() => trips.search(any())).thenAnswer((_) async => const PageResult<Trip>([], false));
    when(() => bookings.mine(any())).thenAnswer((_) async => const PageResult<Booking>([], false));
    await sl.reset();
    sl
      ..registerSingleton<TripsRepository>(trips)
      ..registerSingleton<BookingsRepository>(bookings);
  });

  tearDown(sl.reset);

  Future<void> pumpHome(WidgetTester tester, Size screen, Locale locale) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = screen
      ..padding = _bars
      ..viewPadding = _bars;
    addTearDown(tester.view.reset);
    final auth = _MockAuth();
    when(() => auth.state).thenReturn(const AuthUnauthenticated());
    final unread = _MockUnread();
    when(() => unread.state).thenReturn(0);
    const tab = AppNavigationItem(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: 'x');
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<UnreadCubit>.value(value: unread),
        ],
        child: MaterialApp(
          locale: locale,
          supportedLocales: supportedLocales,
          localizationsDelegates: localizationsDelegates,
          theme: AppTheme.light(),
          home: Scaffold(
            body: const HomePage(),
            bottomNavigationBar: AppNavigationBar(
              items: const [tab, tab, tab, tab, tab],
              selectedIndex: 0,
              actionIndex: 2,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final screen in _screens) {
    testWidgets('the invitation is seen whole without scrolling on ${screen.width}x${screen.height}', (tester) async {
      for (final locale in supportedLocales) {
        await pumpHome(tester, screen, locale);
        final banner = tester.getRect(find.byType(PublishBanner)).bottom;
        final bar = tester.getRect(find.byType(AppNavigationBar)).top - _publishButtonRise;
        expect(banner, lessThanOrEqualTo(bar), reason: '$locale');
      }
    });
  }

  testWidgets('the from field takes taps over the header', (tester) async {
    await pumpHome(tester, _screens.first, defaultLocale);
    final label = tester.element(find.byType(HomePage)).l10n.homeFrom;
    expect(find.text(label).hitTestable(), findsOneWidget);
  });
}
