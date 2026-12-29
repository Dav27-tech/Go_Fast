import '../domain/driver_onboarding_models.dart';
import '../domain/driver_onboarding_repository.dart';

abstract interface class DriverOnboardingDataSource {
  Future<DriverVerificationInfo> fetchVerificationStatus();
  Future<void> saveDriverInformation(DriverInformationDraft information);
  Future<void> uploadDocument(
    DriverDocumentType type,
    LocalDriverDocument document,
  );
  Future<void> submitApplication();
}

/// Explicit capability boundary until the backend exposes driver onboarding APIs.
class UnavailableDriverOnboardingDataSource
    implements DriverOnboardingDataSource {
  const UnavailableDriverOnboardingDataSource();

  @override
  Future<DriverVerificationInfo> fetchVerificationStatus() =>
      Future.error(const DriverOnboardingUnavailableException());

  @override
  Future<void> saveDriverInformation(DriverInformationDraft information) =>
      Future.error(const DriverOnboardingUnavailableException());

  @override
  Future<void> uploadDocument(
    DriverDocumentType type,
    LocalDriverDocument document,
  ) => Future.error(const DriverOnboardingUnavailableException());

  @override
  Future<void> submitApplication() =>
      Future.error(const DriverOnboardingUnavailableException());
}

class DriverOnboardingRepositoryImpl implements DriverOnboardingRepository {
  const DriverOnboardingRepositoryImpl(this._dataSource);
  final DriverOnboardingDataSource _dataSource;

  @override
  Future<DriverVerificationInfo> fetchVerificationStatus() =>
      _dataSource.fetchVerificationStatus();

  @override
  Future<void> saveDriverInformation(DriverInformationDraft information) =>
      _dataSource.saveDriverInformation(information);

  @override
  Future<void> uploadDocument(
    DriverDocumentType type,
    LocalDriverDocument document,
  ) => _dataSource.uploadDocument(type, document);

  @override
  Future<void> submitApplication() => _dataSource.submitApplication();
}
