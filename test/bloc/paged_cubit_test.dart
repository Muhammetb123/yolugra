import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yolugra/core/bloc/paged_cubit.dart';
import 'package:yolugra/core/utils/wire.dart';
import 'package:yolugra/features/notifications/domain/app_notification.dart';
import 'package:yolugra/features/notifications/presentation/bloc/notifications_cubits.dart';

class _MockNotifications extends Mock implements NotificationsRepository {}

void main() {
  test('marking all read after the screen closed does not throw', () async {
    final repo = _MockNotifications();
    final request = Completer<void>();
    when(() => repo.markRead()).thenAnswer((_) => request.future);
    final cubit = NotificationsCubit(repo);

    final marking = cubit.markAllRead();
    await cubit.close();
    request.complete();

    await expectLater(marking, completes);
  });

  test('a page that arrives after the screen closed is dropped', () async {
    final page = Completer<PageResult<int>>();
    final cubit = PagedCubit<int>((_) => page.future);

    final loading = cubit.refresh();
    await cubit.close();
    page.complete(const PageResult([1, 2], false));

    await expectLater(loading, completes);
    expect(cubit.state.items, isEmpty);
  });
}
