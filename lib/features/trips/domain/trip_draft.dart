import 'package:equatable/equatable.dart';

import '../../locations/domain/location.dart';

import 'trip.dart';

/// A stop being edited in the publication form.
class StopDraft extends Equatable {
  const StopDraft({this.location, this.meetingPoint = '', this.plannedAt, this.type = StopType.both});

  final Location? location;
  final String meetingPoint;
  final DateTime? plannedAt;
  final StopType type;

  StopDraft copyWith({Location? location, String? meetingPoint, DateTime? Function()? plannedAt, StopType? type}) =>
      StopDraft(
        location: location ?? this.location,
        meetingPoint: meetingPoint ?? this.meetingPoint,
        plannedAt: plannedAt != null ? plannedAt() : this.plannedAt,
        type: type ?? this.type,
      );

  @override
  List<Object?> get props => [location, meetingPoint, plannedAt, type];
}

/// A new trip. The backend validates everything again.
class TripDraft extends Equatable {
  const TripDraft({
    required this.stops,
    required this.departsAt,
    required this.duration,
    required this.vehicleId,
    required this.seats,
    this.price,
    this.priceNegotiable = false,
    this.description = '',
    this.conditions = '',
    this.amenities = const Amenities(),
  });

  final List<StopDraft> stops;
  final DateTime departsAt;
  final Duration duration;
  final String vehicleId;
  final int seats;
  final double? price;
  final bool priceNegotiable;
  final String description;
  final String conditions;
  final Amenities amenities;

  DateTime get arrivesAt => departsAt.add(duration);

  @override
  List<Object?> get props => [
    stops,
    departsAt,
    duration,
    vehicleId,
    seats,
    price,
    priceNegotiable,
    description,
    conditions,
    amenities,
  ];
}

/// A driver's edit of a published trip. Null fields stay unchanged.
class TripPatch {
  const TripPatch({
    this.seats,
    this.price,
    this.clearPrice = false,
    this.priceNegotiable,
    this.description,
    this.conditions,
    this.amenities,
    this.departsAt,
    this.arrivesAt,
    this.meetingPoints = const {},
  });

  final int? seats;
  final double? price;
  final bool clearPrice;
  final bool? priceNegotiable;
  final String? description;
  final String? conditions;
  final Amenities? amenities;
  final DateTime? departsAt;
  final DateTime? arrivesAt;
  final Map<int, String> meetingPoints;
}
