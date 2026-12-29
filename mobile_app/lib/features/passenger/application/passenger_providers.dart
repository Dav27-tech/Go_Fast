import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/unavailable_ride_request_repository.dart';
import '../data/unavailable_trip_history_repository.dart';
import '../domain/passenger_trip_history_repository.dart';
import '../domain/ride_request_repository.dart';

final rideRequestRepositoryProvider = Provider<RideRequestRepository>(
  (ref) => const RideRequestRepositoryImpl(UnavailableRideRequestDataSource()),
);

final passengerTripHistoryRepositoryProvider =
    Provider<PassengerTripHistoryRepository>(
      (ref) => const PassengerTripHistoryRepositoryImpl(
        UnavailablePassengerTripHistoryDataSource(),
      ),
    );
