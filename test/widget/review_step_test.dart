import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yolugra/core/widgets/step_progress.dart';
import 'package:yolugra/app/theme/app_theme.dart';
import 'package:yolugra/features/locations/domain/location.dart';
import 'package:yolugra/features/trip_publication/presentation/bloc/publish_trip_cubit.dart';
import 'package:yolugra/features/trip_publication/presentation/widgets/review_step.dart';
import 'package:yolugra/features/trips/domain/trip.dart';
import 'package:yolugra/features/vehicle/domain/vehicle.dart';

import 'widgets_test.dart' show app;

class _MockTrips extends Mock implements TripsRepository {}

class _MockVehicles extends Mock implements VehicleRepository {}

const _anew = Location(id: 'l-1', nameTk: 'Änew', nameRu: 'Анау', nameEn: 'Anau');
const _balkanabat = Location(id: 'l-2', nameTk: 'Balkanabat', nameRu: 'Балканабад', nameEn: 'Balkanabat');

void main() {
  late PublishTripCubit cubit;

  setUp(() async {
    final vehicles = _MockVehicles();
    when(vehicles.list).thenAnswer(
      (_) async => [const Vehicle(id: 'v-1', brand: 'Toyota', model: 'Camry', color: 'Ak', passengerSeats: 4)],
    );
    cubit = PublishTripCubit(_MockTrips(), vehicles, now: DateTime(2026, 12, 22, 12))
      ..setStopLocation(0, _anew)
      ..setStopLocation(1, _balkanabat);
    await cubit.loadVehicles();
    cubit.goTo(PublishStep.review);
  });

  tearDown(() => cubit.close());

  Future<void> pumpReview(WidgetTester tester) => tester.pumpWidget(
    app(
      BlocProvider.value(
        value: cubit,
        child: const SizedBox(height: 1200, child: ReviewStep()),
      ),
    ),
  );

  testWidgets('the review shows every block, the price included', (tester) async {
    await pumpReview(tester);
    for (final text in ['Änew', 'Balkanabat', 'Toyota Camry · Ak', 'Amatlyk', 'Baha']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.byIcon(Icons.edit_rounded), findsNWidgets(5));
  });

  testWidgets('each edit button opens its own step', (tester) async {
    await pumpReview(tester);
    const steps = [
      PublishStep.route,
      PublishStep.schedule,
      PublishStep.vehicle,
      PublishStep.comfort,
      PublishStep.price,
    ];
    for (final (i, step) in steps.indexed) {
      final button = find.byIcon(Icons.edit_rounded).at(i);
      await tester.ensureVisible(button);
      await tester.tap(button);
      expect(cubit.state.step, step);
    }
  });

  testWidgets('the step progress fills one bar per reached step', (tester) async {
    await tester.pumpWidget(app(const StepProgress(current: 2, total: 6)));
    final bars = tester.widgetList<AnimatedContainer>(find.byType(AnimatedContainer));
    expect(bars, hasLength(6));
    expect(bars.where((b) => (b.decoration! as BoxDecoration).color == AppColors.amber), hasLength(2));
  });
}
