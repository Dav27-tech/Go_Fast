import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/unavailable_driver_onboarding_repository.dart';
import '../domain/driver_onboarding_models.dart';
import '../domain/driver_onboarding_repository.dart';

final driverOnboardingRepositoryProvider = Provider<DriverOnboardingRepository>(
  (ref) => const DriverOnboardingRepositoryImpl(
    UnavailableDriverOnboardingDataSource(),
  ),
);

final driverOnboardingControllerProvider =
    NotifierProvider<DriverOnboardingController, DriverOnboardingState>(
      DriverOnboardingController.new,
    );

class DriverOnboardingState {
  const DriverOnboardingState({
    this.documents = const {},
    this.documentErrors = const {},
    this.verification = const DriverVerificationInfo(
      state: DriverVerificationState.incompleteApplication,
    ),
    this.personalInformation,
    this.generalError,
  });

  final Map<DriverDocumentType, LocalDriverDocument> documents;
  final Map<DriverDocumentType, String> documentErrors;
  final DriverVerificationInfo verification;
  final DriverPersonalInformation? personalInformation;
  final String? generalError;

  DriverOnboardingState copyWith({
    Map<DriverDocumentType, LocalDriverDocument>? documents,
    Map<DriverDocumentType, String>? documentErrors,
    DriverVerificationInfo? verification,
    DriverPersonalInformation? personalInformation,
    String? generalError,
    bool clearGeneralError = false,
  }) => DriverOnboardingState(
    documents: Map.unmodifiable(documents ?? this.documents),
    documentErrors: Map.unmodifiable(documentErrors ?? this.documentErrors),
    verification: verification ?? this.verification,
    personalInformation: personalInformation ?? this.personalInformation,
    generalError: clearGeneralError ? null : generalError ?? this.generalError,
  );
}

class DriverOnboardingController extends Notifier<DriverOnboardingState> {
  @override
  DriverOnboardingState build() => const DriverOnboardingState();

  void beginApplication(
    DriverVerificationInfo verification, {
    required DriverPersonalInformation personalInformation,
  }) {
    state = DriverOnboardingState(
      verification: verification,
      personalInformation: personalInformation,
    );
  }

  void selectDocument(DriverDocumentType type, LocalDriverDocument document) {
    final documents = {...state.documents, type: document};
    final errors = {...state.documentErrors}..remove(type);
    state = state.copyWith(
      documents: documents,
      documentErrors: errors,
      clearGeneralError: true,
    );
  }

  void removeDocument(DriverDocumentType type) {
    final documents = {...state.documents}..remove(type);
    final errors = {...state.documentErrors}..remove(type);
    state = state.copyWith(documents: documents, documentErrors: errors);
  }

  void setDocumentError(DriverDocumentType type, String message) {
    state = state.copyWith(
      documentErrors: {...state.documentErrors, type: message},
    );
  }

  void setGeneralError(String message) {
    state = state.copyWith(generalError: message);
  }
}
