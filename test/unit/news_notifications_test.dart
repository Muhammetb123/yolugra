import 'package:flutter_test/flutter_test.dart';
import 'package:yolugra/app/localization/generated/app_localizations_ru.dart';
import 'package:yolugra/app/router/app_router.dart';
import 'package:yolugra/features/locations/domain/location.dart';
import 'package:yolugra/features/notifications/data/notifications_repository_impl.dart';
import 'package:yolugra/features/notifications/data/push_service.dart';
import 'package:yolugra/features/notifications/domain/app_notification.dart';
import 'package:yolugra/features/notifications/presentation/notification_target.dart';
import 'package:yolugra/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:yolugra/features/profile/data/profile_repository_impl.dart';

void main() {
  const mary = Location(id: 'm', type: LocationType.city, nameTk: 'Mary', nameRu: 'Мары', nameEn: 'Mary');

  test('a news row brings its own text, target and search route', () {
    final n = notificationFromJson(const {
      'id': 'n1',
      'type': 'news',
      'read': false,
      'created_at': '2026-11-30T03:00:00Z',
      'title': 'Новые маршруты',
      'body': 'Ищите поездки в Мары',
      'target': 'search',
      'to': {'id': 'm', 'type': 'city', 'name_tk': 'Mary', 'name_ru': 'Мары', 'name_en': 'Mary'},
    });
    expect([n.type, n.target, n.to?.id, n.from], [NotificationType.news, NewsTarget.search, 'm', null]);
    expect(notificationText(AppLocalizationsRu(), 'ru', n), 'Новые маршруты');
    expect(n.markRead().title, 'Новые маршруты');

    // An unknown target falls back to the notification list.
    final odd = notificationFromJson(const {
      'id': 'n2',
      'type': 'news',
      'created_at': '2026-11-30T03:00:00Z',
      'target': 'url',
    });
    expect(odd.target, NewsTarget.inbox);
  });

  test('a news push carries the target and place ids', () {
    final p = PushPayload.fromData(const {'type': 'news', 'notification_id': 'n1', 'target': 'search', 'to_id': 'm'});
    expect([p.type, p.target, p.fromId, p.toId], [NotificationType.news, NewsTarget.search, null, 'm']);
  });

  test('news opens search results for a route, otherwise the plain screen', () {
    final results = newsRoute(NewsTarget.search, to: mary);
    expect(results, isA<SearchResultsRoute>());
    expect((results.args as SearchResultsRouteArgs).query.to, mary);
    expect(newsRoute(NewsTarget.search), isA<SearchRoute>());
    expect(newsRoute(NewsTarget.publish), isA<PublishTripRoute>());
    expect(newsRoute(NewsTarget.inbox), isA<NotificationsRoute>());
  });

  test('the news setting is read from the profile and defaults to on', () {
    final base = {'id': 'u', 'first_name': 'A', 'last_name': 'B', 'member_since': '2026-01-01T00:00:00Z'};
    expect(profileFromJson({...base, 'news_push': false}).newsPush, isFalse);
    expect(profileFromJson(base).newsPush, isTrue);
  });
}
