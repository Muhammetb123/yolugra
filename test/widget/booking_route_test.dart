import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yolugra/features/bookings/domain/booking.dart';
import 'package:yolugra/features/trip_details/presentation/widgets/booking_route.dart';
import 'package:yolugra/features/trip_details/presentation/widgets/booking_sheet.dart';
import 'package:yolugra/init/dependency_injection.dart';

import '../helpers/fixtures.dart';
import 'widgets_test.dart' show app;

class _MockBookings extends Mock implements BookingsRepository {}

void main() {
  testWidgets('the seat request shows the searched places without a way to change them', (tester) async {
    await sl.reset();
    sl.registerSingleton<BookingsRepository>(_MockBookings());
    addTearDown(sl.reset);
    final trip = sampleTrip();
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showBookingSheet(context, trip, pickup: 0, dropoff: 1),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final route = tester.widget<BookingRoute>(find.byType(BookingRoute));
    expect(route.pickup, trip.stops[0].location.nameTk);
    expect(route.dropoff, trip.stops[1].location.nameTk);
    expect(find.byType(DropdownButtonFormField<int>), findsNothing);
  });
}
