import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yolugra/features/settings/domain/settings_repository.dart';
import 'package:yolugra/features/settings/presentation/bloc/settings_cubit.dart';

class _MockSettings extends Mock implements SettingsRepository {}

void main() {
  late _MockSettings settings;

  setUpAll(() => registerFallbackValue(const Locale('tk')));

  setUp(() {
    settings = _MockSettings();
    when(() => settings.saveLocale(any())).thenAnswer((_) async {});
  });

  testWidgets('the app starts in Turkmen on a phone set to Russian', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('ru');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    expect(SettingsCubit(settings).state, const Locale('tk'));
  });

  test('the language the user chose is kept', () async {
    when(() => settings.locale).thenReturn(const Locale('ru'));
    expect(SettingsCubit(settings).state, const Locale('ru'));
  });

  test('a new choice is shown and saved', () async {
    final cubit = SettingsCubit(settings);
    await cubit.setLocale(const Locale('en'));
    expect(cubit.state, const Locale('en'));
    verify(() => settings.saveLocale(const Locale('en'))).called(1);
  });
}
