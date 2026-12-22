import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yolugra/app/localization/l10n.dart';
import 'package:yolugra/app/theme/app_theme.dart';
import 'package:yolugra/core/utils/safe_insets.dart';
import 'package:yolugra/core/widgets/app_buttons.dart';
import 'package:yolugra/core/widgets/price_button.dart';
import 'package:yolugra/features/bookings/domain/booking.dart';
import 'package:yolugra/features/trip_details/presentation/widgets/booking_sheet.dart';
import 'package:yolugra/features/vehicle/domain/vehicle.dart';
import 'package:yolugra/features/vehicle/presentation/pages/vehicle_form_page.dart';
import 'package:yolugra/init/dependency_injection.dart';

import '../helpers/fixtures.dart';

class _MockVehicles extends Mock implements VehicleRepository {}

class _MockBookings extends Mock implements BookingsRepository {}

const _screen = Size(360, 800);

/// Three-button navigation on Android 15 and later, where the app draws behind the bar.
const _navigationBar = 48.0;

void main() {
  setUp(() async {
    await sl.reset();
    sl
      ..registerSingleton<VehicleRepository>(_MockVehicles())
      ..registerSingleton<BookingsRepository>(_MockBookings());
  });

  tearDown(sl.reset);

  Future<void> pumpScreen(WidgetTester tester, Widget home) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = _screen
      ..padding = const FakeViewPadding(bottom: _navigationBar)
      ..viewPadding = const FakeViewPadding(bottom: _navigationBar);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tk'),
        supportedLocales: supportedLocales,
        localizationsDelegates: localizationsDelegates,
        theme: AppTheme.light(),
        home: home,
      ),
    );
  }

  Future<void> expectAboveBar(WidgetTester tester, Finder button) async {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.getRect(button).bottom, lessThanOrEqualTo(_screen.height - _navigationBar));
  }

  testWidgets('the save button of the vehicle form ends above the navigation bar', (tester) async {
    await pumpScreen(tester, const VehicleFormPage());
    await expectAboveBar(tester, find.byType(PrimaryButton));
  });

  testWidgets('the send button of the seat request ends above the navigation bar', (tester) async {
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => showBookingSheet(context, sampleTrip()), child: const Text('open')),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(PriceButton)).bottom, lessThanOrEqualTo(_screen.height - _navigationBar));
  });

  testWidgets('no gap is added above a bottom bar of the app', (tester) async {
    late EdgeInsets padding;
    await pumpScreen(
      tester,
      Scaffold(
        bottomNavigationBar: const SizedBox(height: 80),
        body: Builder(
          builder: (context) {
            padding = withBottomInset(context, const EdgeInsets.all(16));
            return const SizedBox();
          },
        ),
      ),
    );
    expect(padding, const EdgeInsets.all(16));
  });

  test('the system navigation bar follows the theme of the app', () {
    final dark = AppTheme.systemBars(AppTheme.dark().colorScheme);
    final light = AppTheme.systemBars(AppTheme.light().colorScheme);
    expect(dark.systemNavigationBarIconBrightness, Brightness.light);
    expect(light.systemNavigationBarIconBrightness, Brightness.dark);
  });
}
