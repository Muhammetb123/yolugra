import 'package:flutter_test/flutter_test.dart';
import 'package:yolugra/core/bloc/paged_cubit.dart';
import 'package:yolugra/features/home/presentation/bloc/home_cubit.dart';

import '../helpers/fixtures.dart';

void main() {
  group('invitesToPublish', () {
    test('invites anyone without a trip of their own coming up', () {
      expect(const HomeState(status: LoadStatus.success).invitesToPublish, isTrue);
    });

    test('does not invite a driver with a trip coming up', () {
      final state = HomeState(status: LoadStatus.success, upcomingDrives: [sampleTrip()]);
      expect(state.invitesToPublish, isFalse);
    });

    test('waits until the feed has loaded', () {
      expect(const HomeState(status: LoadStatus.loading).invitesToPublish, isFalse);
      expect(const HomeState(status: LoadStatus.failure).invitesToPublish, isFalse);
    });
  });
}
