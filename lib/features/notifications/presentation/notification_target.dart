import 'package:auto_route/auto_route.dart';

import '../../../app/router/app_router.dart';
import '../../locations/domain/location.dart';
import '../../trips/domain/trip.dart';
import '../domain/app_notification.dart';

/// Where a news notification leads: trip search (straight to results when the news
/// names a route), the publication form, or the notification list.
PageRouteInfo newsRoute(NewsTarget target, {Location? from, Location? to}) => switch (target) {
      NewsTarget.search when from != null || to != null => SearchResultsRoute(query: SearchQuery(from: from, to: to)),
      NewsTarget.search => const SearchRoute(),
      NewsTarget.publish => const PublishTripRoute(),
      NewsTarget.inbox => const NotificationsRoute(),
    };

/// Opens the screen a notification is about. The inbox and tapped pushes share it.
/// [newsTarget], [from] and [to] are used for news only.
void openNotificationTarget(
  StackRouter router,
  NotificationType type, {
  String? tripId,
  String? bookingId,
  NewsTarget newsTarget = NewsTarget.inbox,
  Location? from,
  Location? to,
}) {
  switch (type) {
    case NotificationType.news:
      final route = newsRoute(newsTarget, from: from, to: to);
      // Search and publish are tabs of the main shell: switch to them instead of stacking a copy.
      if (route is SearchRoute || route is PublishTripRoute) {
        router.navigate(route);
      } else {
        router.push(route);
      }
    case NotificationType.bookingRequested:
    case NotificationType.bookingCancelledByPassenger:
      if (tripId != null) router.push(TripManageRoute(tripId: tripId));
    case NotificationType.reviewReceived:
      router.push(const ProfileRoute());
    case NotificationType.tripCompleted:
    case NotificationType.tripReminder:
      if (bookingId != null) {
        router.push(BookingDetailsRoute(bookingId: bookingId));
      } else if (tripId != null) {
        router.push(TripManageRoute(tripId: tripId));
      }
    default:
      if (bookingId != null) {
        router.push(BookingDetailsRoute(bookingId: bookingId));
      } else if (tripId != null) {
        router.push(TripDetailsRoute(tripId: tripId));
      } else {
        router.push(const NotificationsRoute());
      }
  }
}
