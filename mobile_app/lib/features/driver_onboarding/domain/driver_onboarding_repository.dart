import 'driver_onboarding_models.dart';

abstract interface class DriverOnboardingRepository {
  Future<DriverVerificationInfo> fetchVerificationStatus();
  Future<void> saveDriverInformation(DriverInformationDraft information);
  Future<void> uploadDocument(
    DriverDocumentType type,
    LocalDriverDocument document,
  );
  Future<void> submitApplication();
}

class DriverOnboardingUnavailableException implements Exception {
  const DriverOnboardingUnavailableException();

  @override
  String toString() =>
      'L’envoi et la vérification du dossier chauffeur ne sont pas encore disponibles.';
}
