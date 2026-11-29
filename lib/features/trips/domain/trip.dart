import 'package:equatable/equatable.dart';

import '../../../core/utils/wire.dart';
import '../../bookings/domain/booking_status.dart';
import '../../locations/domain/location.dart';
import '../../profile/domain/profile.dart';
import '../../vehicle/domain/vehicle.dart';

import 'amenities.dart';
import 'search_query.dart';
import 'trip_draft.dart';

export 'amenities.dart';
export 'search_query.dart';
export 'trip_draft.dart';

/// "active" is the published state.
enum TripStatus {
  active,
  full,
  inProgress,
  completed,
  cancelled,
  expired;

  bool get bookable => this == active || this == full;
  bool get upcoming => this == active || this == full || this == inProgress;
}

enum StopType {
  pickup,
  dropoff,
  both;

  bool get allowsPickup => this != dropoff;
  bool get allowsDropoff => this != pickup;
}

class TripStop extends Equatable {
  const TripStop({
    required this.order,
    required this.location,
    this.meetingPoint,
    this.plannedAt,
    this.type = StopType.both,
  });

  final int order;
  final Location location;
  final String? meetingPoint;
  final DateTime? plannedAt;
  final StopType type;

  @override
  List<Object?> get props => [order, location, meetingPoint, plannedAt, type];
}

/// The matched part of a trip in search results.
class SegmentMatch extends Equatable {
  const SegmentMatch({required this.pickupOrder, required this.dropoffOrder, required this.freeSeats});

  final int pickupOrder;
  final int dropoffOrder;
  final int freeSeats;

  @override
  List<Object?> get props => [pickupOrder, dropoffOrder, freeSeats];
}

class TripViewer extends Equatable {
  const TripViewer({required this.isDriver, this.bookingId, this.bookingStatus});

  final bool isDriver;
  final String? bookingId;
  final BookingStatus? bookingStatus;

  @override
  List<Object?> get props => [isDriver, bookingId, bookingStatus];
}

class Trip extends Equatable {
  const Trip({
    required this.id,
    required this.status,
    required this.driver,
    required this.stops,
    required this.departsAt,
    required this.arrivesAt,
    required this.seatsTotal,
    required this.freeBySegment,
    this.vehicle,
    this.price,
    this.priceNegotiable = false,
    this.currency = 'TMT',
    this.description,
    this.conditions,
    this.amenities = const Amenities(),
    this.match,
    this.viewer,
    this.pendingRequests,
    this.approvedSeats,
  });

  final String id;
  final TripStatus status;
  final UserSummary driver;
  final Vehicle? vehicle;
  final List<TripStop> stops;
  final DateTime departsAt;
  final DateTime arrivesAt;
  final int seatsTotal;

  /// Free seats on each segment: element i is the part from stop i to stop i+1.
  /// It is a snapshot for display; the backend re-checks seats on every request.
  final List<int> freeBySegment;
  final double? price;
  final bool priceNegotiable;
  final String currency;
  final String? description;
  final String? conditions;
  final Amenities amenities;
  final SegmentMatch? match;
  final TripViewer? viewer;
  final int? pendingRequests;
  final int? approvedSeats;

  TripStop get origin => stops.first;
  TripStop get destination => stops.last;
  bool get isMine => viewer?.isDriver ?? false;

  /// Free seats on every segment of [from, to).
  int freeSeats(int from, int to) {
    if (from < 0 || to > stops.length - 1 || from >= to || freeBySegment.isEmpty) return 0;
    return freeBySegment.sublist(from, to).reduce((a, b) => a < b ? a : b);
  }

  /// The pickup and drop-off to show for this trip: the search match or the whole route.
  (int, int) get defaultSegment => match != null ? (match!.pickupOrder, match!.dropoffOrder) : (0, stops.length - 1);

  @override
  List<Object?> get props => [
    id,
    status,
    driver,
    vehicle,
    stops,
    departsAt,
    arrivesAt,
    seatsTotal,
    freeBySegment,
    price,
    priceNegotiable,
    description,
    conditions,
    amenities,
    match,
    viewer,
    pendingRequests,
    approvedSeats,
  ];
}

enum TripScope { upcoming, history }

abstract interface class TripsRepository {
  Future<PageResult<Trip>> search(SearchQuery query, {int page = 1});
  Future<Trip> trip(String id);
  Future<Trip> publish(TripDraft draft);
  Future<Trip> update(String id, TripPatch patch);
  Future<Trip> cancel(String id);
  Future<Trip> complete(String id);
  Future<PageResult<Trip>> mine(TripScope scope, {int page = 1});
}
