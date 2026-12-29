import '../domain/passenger_trip_history_repository.dart';
import '../domain/passenger_trip_models.dart';

abstract interface class PassengerTripHistoryDataSource {
  Future<List<PassengerTripSummary>> fetchHistory();
}

class UnavailablePassengerTripHistoryDataSource
    implements PassengerTripHistoryDataSource {
  const UnavailablePassengerTripHistoryDataSource();

  @override
  Future<List<PassengerTripSummary>> fetchHistory() =>
      Future.error(const PassengerTripHistoryUnavailableException());
}

class PassengerTripHistoryRepositoryImpl
    implements PassengerTripHistoryRepository {
  const PassengerTripHistoryRepositoryImpl(this._dataSource);
  final PassengerTripHistoryDataSource _dataSource;

  @override
  Future<List<PassengerTripSummary>> fetchHistory() =>
      _dataSource.fetchHistory();
}
