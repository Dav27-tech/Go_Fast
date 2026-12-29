import '../domain/driver_operations_models.dart';
import '../domain/driver_operations_repository.dart';

abstract interface class DriverOperationsDataSource {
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

class UnavailableDriverOperationsDataSource
    implements DriverOperationsDataSource {
  const UnavailableDriverOperationsDataSource();

  Never _unavailable() => throw const DriverOperationsUnavailableException();

  @override
  Future<DriverAvailability> getAvailability() async => _unavailable();
  @override
  Future<DriverAvailability> setAvailability(
    DriverAvailability availability,
  ) async => _unavailable();
  @override
  Future<ActiveDriverTrip?> getCurrentTrip() async => _unavailable();
  @override
  Future<List<DriverTripRequest>> getIncomingRequests() async => _unavailable();
  @override
  Future<void> respondToRequest(
    String requestId,
    DriverTripDecision decision,
  ) async => _unavailable();
  @override
  Future<void> completeTrip(String tripId) async => _unavailable();
  @override
  Future<List<ActiveDriverTrip>> getTripHistory() async => _unavailable();
  @override
  Future<DriverEarningsSummary> getEarningsSummary() async => _unavailable();
  @override
  Future<List<DriverEarningsTransaction>> getEarningsTransactions() async =>
      _unavailable();
  @override
  Future<DriverVehicleInfo?> getVehicleInfo() async => _unavailable();
}

class DriverOperationsRepositoryImpl implements DriverOperationsRepository {
  const DriverOperationsRepositoryImpl(this._dataSource);
  final DriverOperationsDataSource _dataSource;

  @override
  Future<DriverAvailability> getAvailability() => _dataSource.getAvailability();
  @override
  Future<DriverAvailability> setAvailability(DriverAvailability availability) =>
      _dataSource.setAvailability(availability);
  @override
  Future<ActiveDriverTrip?> getCurrentTrip() => _dataSource.getCurrentTrip();
  @override
  Future<List<DriverTripRequest>> getIncomingRequests() =>
      _dataSource.getIncomingRequests();
  @override
  Future<void> respondToRequest(
    String requestId,
    DriverTripDecision decision,
  ) => _dataSource.respondToRequest(requestId, decision);
  @override
  Future<void> completeTrip(String tripId) => _dataSource.completeTrip(tripId);
  @override
  Future<List<ActiveDriverTrip>> getTripHistory() =>
      _dataSource.getTripHistory();
  @override
  Future<DriverEarningsSummary> getEarningsSummary() =>
      _dataSource.getEarningsSummary();
  @override
  Future<List<DriverEarningsTransaction>> getEarningsTransactions() =>
      _dataSource.getEarningsTransactions();
  @override
  Future<DriverVehicleInfo?> getVehicleInfo() => _dataSource.getVehicleInfo();
}
