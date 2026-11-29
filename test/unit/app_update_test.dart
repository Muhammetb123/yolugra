import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yolugra/core/config/app_build.dart';
import 'package:yolugra/features/app_update/data/app_update_repository_impl.dart';
import 'package:yolugra/features/app_update/domain/app_update.dart';
import 'package:yolugra/features/app_update/presentation/bloc/app_update_cubit.dart';

class _Repo implements AppUpdateRepository {
  UpdateInfo next = UpdateInfo.none;
  Object? error;
  int calls = 0;

  @override
  Future<UpdateInfo> check() async {
    calls++;
    if (error != null) throw error!;
    return next;
  }
}

class _Updater implements StoreUpdater {
  bool? immediate;
  bool result = true;

  @override
  Future<bool> update({required bool immediate, required String storeUrl}) async {
    this.immediate = immediate;
    return result;
  }
}

void main() {
  late _Repo repo;
  late _Updater updater;
  late SharedPreferences prefs;
  var now = DateTime(2026, 11, 29, 12);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repo = _Repo();
    updater = _Updater();
    now = DateTime(2026, 11, 29, 12);
  });

  AppUpdateCubit make({Stream<void>? refused}) =>
      AppUpdateCubit(repo, updater, prefs, refused: refused, now: () => now);

  test('reads the backend answer', () {
    final i = updateInfoFromJson(const {
      'update': 'required',
      'latest_build': 3,
      'store_url': 'https://x',
      'message': ' ',
    });
    expect([i.kind, i.latestBuild, i.storeUrl, i.message], [UpdateKind.required, 3, 'https://x', null]);
    expect(updateInfoFromJson(const {'update': 'something'}).kind, UpdateKind.none);
    expect(const AppBuild(platform: 'android', build: 2).headers, {'X-App-Platform': 'android', 'X-App-Build': '2'});
    expect(AppBuild.none.headers, isEmpty);
  });

  test('an optional update is offered once; "Later" silences that build for three days', () async {
    final cubit = make();
    addTearDown(cubit.close);
    repo.next = const UpdateInfo(kind: UpdateKind.optional, latestBuild: 3);
    await cubit.check();
    expect(cubit.state.offer, isTrue);

    await cubit.postpone();
    expect(cubit.state.offer, isFalse);
    now = now.add(const Duration(days: 1));
    await cubit.check(force: true);
    expect(cubit.state.offer, isFalse, reason: 'postponed for this build');

    // A newer build is offered again; so is the same one after three days.
    repo.next = const UpdateInfo(kind: UpdateKind.optional, latestBuild: 4);
    await cubit.check(force: true);
    expect(cubit.state.offer, isTrue);
    repo.next = const UpdateInfo(kind: UpdateKind.optional, latestBuild: 3);
    now = now.add(const Duration(days: 3));
    await cubit.check(force: true);
    expect(cubit.state.offer, isTrue);
  });

  test('checks are throttled, and a failed check changes nothing', () async {
    final cubit = make();
    addTearDown(cubit.close);
    await cubit.check();
    await cubit.check();
    expect(repo.calls, 1);

    repo.error = Exception('offline');
    now = now.add(const Duration(hours: 7));
    await cubit.check();
    expect([repo.calls, cubit.state.required], [2, false]);
  });

  test('a 426 from the API blocks at once and runs the immediate flow', () async {
    final refused = StreamController<void>();
    addTearDown(refused.close);
    final cubit = make(refused: refused.stream);
    addTearDown(cubit.close);
    repo.next = const UpdateInfo(kind: UpdateKind.required, latestBuild: 3, storeUrl: 'https://play');

    refused.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.required, isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.info.storeUrl, 'https://play');

    expect(await cubit.update(), isTrue);
    expect([updater.immediate, cubit.state.updating], [true, false]);
  });
}
