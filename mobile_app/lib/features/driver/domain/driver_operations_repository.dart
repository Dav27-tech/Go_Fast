import 'driver_operations_models.dart';

abstract interface class DriverOperationsRepository {
  Future<DriverAvailability> getAvailability();
  Future<DriverAvailability> setAvailability(DriverAvailability availability);
  Future<ActiveDriverTrip?> getCurrentTrip();
  Future<List<DriverTripRequest>> getIncomingRequests();
  Future<void> respondToRequest(String requestId, DriverTripDecision decision);
  Future<void> completeTrip(String tripId);
  Future<List<ActiveDriverTrip>> getTripHistory();
  Future<DriverEarningsSummary> getEarningsSummary();
  Future<List<DriverEarningsTransaction>> getEarningsTransactions();
  Future<DriverVehicleInfo?> getVehicleInfo();
}

class DriverOperationsUnavailableException implements Exception {
  const DriverOperationsUnavailableException();

  @override
  String toString() =>
      'Cette fonction chauffeur n’est pas encore disponible dans le service GOFAST.';
}
