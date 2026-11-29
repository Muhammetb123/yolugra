import 'package:equatable/equatable.dart';

import '../../locations/domain/location.dart';

import 'amenities.dart';

enum TimeWindow { any, morning, afternoon, evening }

enum SearchSort { departure, priceAsc, priceDesc, rating }

class SearchQuery extends Equatable {
  const SearchQuery({
    this.from,
    this.to,
    this.date,
    this.seats = 1,
    this.timeWindow = TimeWindow.any,
    this.priceMax,
    this.airConditioning = false,
    this.petsAllowed = false,
    this.noSmoking = false,
    this.childSeat = false,
    this.minLuggage,
    this.topRated = false,
    this.sort = SearchSort.departure,
  });

  final Location? from;
  final Location? to;
  final DateTime? date;
  final int seats;
  final TimeWindow timeWindow;
  final double? priceMax;
  final bool airConditioning;
  final bool petsAllowed;
  final bool noSmoking;
  final bool childSeat;
  final LuggageSize? minLuggage;
  final bool topRated;
  final SearchSort sort;

  int get activeFilters => [
        timeWindow != TimeWindow.any,
        priceMax != null,
        airConditioning,
        petsAllowed,
        noSmoking,
        childSeat,
        minLuggage != null,
        topRated,
      ].where((f) => f).length;

  SearchQuery copyWith({
    Location? Function()? from,
    Location? Function()? to,
    DateTime? Function()? date,
    int? seats,
    TimeWindow? timeWindow,
    double? Function()? priceMax,
    bool? airConditioning,
    bool? petsAllowed,
    bool? noSmoking,
    bool? childSeat,
    LuggageSize? Function()? minLuggage,
    bool? topRated,
    SearchSort? sort,
  }) =>
      SearchQuery(
        from: from != null ? from() : this.from,
        to: to != null ? to() : this.to,
        date: date != null ? date() : this.date,
        seats: seats ?? this.seats,
        timeWindow: timeWindow ?? this.timeWindow,
        priceMax: priceMax != null ? priceMax() : this.priceMax,
        airConditioning: airConditioning ?? this.airConditioning,
        petsAllowed: petsAllowed ?? this.petsAllowed,
        noSmoking: noSmoking ?? this.noSmoking,
        childSeat: childSeat ?? this.childSeat,
        minLuggage: minLuggage != null ? minLuggage() : this.minLuggage,
        topRated: topRated ?? this.topRated,
        sort: sort ?? this.sort,
      );

  /// Keeps the route, date and seats; clears every filter.
  SearchQuery withoutFilters() => SearchQuery(from: from, to: to, date: date, seats: seats, sort: sort);

  @override
  List<Object?> get props => [from, to, date, seats, timeWindow, priceMax, airConditioning, petsAllowed, noSmoking,
        childSeat, minLuggage, topRated, sort];
}
