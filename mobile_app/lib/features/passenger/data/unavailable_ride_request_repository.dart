import '../domain/ride_request_models.dart';
import '../domain/ride_request_repository.dart';

abstract interface class RideRequestDataSource {
  Future<void> requestRide(RideRequestDraft draft);
}

class UnavailableRideRequestDataSource implements RideRequestDataSource {
  const UnavailableRideRequestDataSource();

  @override
  Future<void> requestRide(RideRequestDraft draft) =>
      Future.error(const RideRequestUnavailableException());
}

class RideRequestRepositoryImpl implements RideRequestRepository {
  const RideRequestRepositoryImpl(this._dataSource);
  final RideRequestDataSource _dataSource;

  @override
  Future<void> requestRide(RideRequestDraft draft) =>
      _dataSource.requestRide(draft);
}
