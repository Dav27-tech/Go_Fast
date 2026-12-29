import 'ride_request_models.dart';

abstract interface class RideRequestRepository {
  Future<void> requestRide(RideRequestDraft draft);
}

class RideRequestUnavailableException implements Exception {
  const RideRequestUnavailableException();

  @override
  String toString() =>
      'La réservation et la recherche de chauffeur ne sont pas encore disponibles.';
}
