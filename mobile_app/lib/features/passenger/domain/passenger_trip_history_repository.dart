import 'passenger_trip_models.dart';

abstract interface class PassengerTripHistoryRepository {
  Future<List<PassengerTripSummary>> fetchHistory();
}

class PassengerTripHistoryUnavailableException implements Exception {
  const PassengerTripHistoryUnavailableException();

  @override
  String toString() => 'L’historique des courses n’est pas encore disponible.';
}
