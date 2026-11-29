import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yolugra/features/profile/domain/profile.dart';
import 'package:yolugra/features/settings/presentation/bloc/news_setting_cubit.dart';

class _Profiles extends Mock implements ProfileRepository {}

Profile _profile({required bool news}) =>
    Profile(id: 'u', firstName: 'A', lastName: 'B', memberSince: DateTime(2026), newsPush: news);

void main() {
  late _Profiles profiles;

  setUp(() => profiles = _Profiles());

  test('loads the choice from the profile and saves a change', () async {
    when(profiles.me).thenAnswer((_) async => _profile(news: true));
    when(() => profiles.update(newsPush: false)).thenAnswer((_) async => _profile(news: false));
    final cubit = NewsSettingCubit(profiles);
    addTearDown(cubit.close);

    await cubit.set(false);
    expect(cubit.state.on, isNull, reason: 'nothing to change before the profile loads');

    await cubit.load();
    expect(cubit.state.on, isTrue);
    await cubit.set(false);
    expect([cubit.state.on, cubit.state.saving, cubit.state.error], [false, false, null]);
    verify(() => profiles.update(newsPush: false)).called(1);
  });

  test('a refused change puts the switch back and reports', () async {
    when(profiles.me).thenAnswer((_) async => _profile(news: true));
    when(() => profiles.update(newsPush: false)).thenThrow(Exception('offline'));
    final cubit = NewsSettingCubit(profiles);
    addTearDown(cubit.close);
    await cubit.load();

    await cubit.set(false);
    expect(cubit.state.on, isTrue);
    expect(cubit.state.error, isNotNull);
  });
}
