import 'package:flutter_test/flutter_test.dart';
import 'package:yolugra/core/bloc/paged_cubit.dart';
import 'package:yolugra/features/home/presentation/bloc/home_cubit.dart';

import '../helpers/fixtures.dart';

void main() {
  group('invitesToPublish', () {
    const loaded = HomeState(status: LoadStatus.success);

    test('invites a newcomer who has never driven', () {
      expect(loaded.invitesToPublish(completedDrives: 0), isTrue);
    });

    test('does not invite someone who has driven before', () {
      expect(loaded.invitesToPublish(completedDrives: 3), isFalse);
    });

    test('does not invite a first-time driver with a trip coming up', () {
      final state = HomeState(status: LoadStatus.success, upcomingDrives: [sampleTrip()]);
      expect(state.invitesToPublish(completedDrives: 0), isFalse);
    });

    test('waits until the feed has loaded', () {
      expect(const HomeState(status: LoadStatus.loading).invitesToPublish(completedDrives: 0), isFalse);
      expect(const HomeState(status: LoadStatus.failure).invitesToPublish(completedDrives: 0), isFalse);
    });
  });
}
