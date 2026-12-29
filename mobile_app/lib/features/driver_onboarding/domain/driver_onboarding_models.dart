enum DriverVerificationState {
  incompleteApplication,
  documentsAwaitingSubmission,
  pendingReview,
  approved,
  rejected,
  resubmissionRequired,
}

class DriverVerificationInfo {
  const DriverVerificationInfo({
    required this.state,
    this.rejectionReason,
    this.reviewedAt,
  });

  final DriverVerificationState state;
  final String? rejectionReason;
  final DateTime? reviewedAt;

  factory DriverVerificationInfo.fromApi(Map<String, dynamic> json) {
    final rawState =
        json['driverVerificationStatus'] ?? json['verificationStatus'];
    final state = switch (rawState) {
      // The current API creates a profile as pending before it has any
      // document-submission workflow, so this is incomplete, not in review.
      'pending' ||
      'incompleteApplication' => DriverVerificationState.incompleteApplication,
      'documentsAwaitingSubmission' =>
        DriverVerificationState.documentsAwaitingSubmission,
      'pending_review' ||
      'pendingReview' => DriverVerificationState.pendingReview,
      'approved' => DriverVerificationState.approved,
      'rejected' => DriverVerificationState.rejected,
      'resubmission_required' ||
      'resubmissionRequired' => DriverVerificationState.resubmissionRequired,
      _ => DriverVerificationState.incompleteApplication,
    };
    return DriverVerificationInfo(
      state: state,
      rejectionReason: json['rejectionReason'] as String?,
      reviewedAt: DateTime.tryParse(json['reviewedAt'] as String? ?? ''),
    );
  }
}

enum DriverDocumentType { identityDocument, licence, selfie, vehicleEvidence }

extension DriverDocumentTypeDetails on DriverDocumentType {
  String get title => switch (this) {
    DriverDocumentType.identityDocument => 'Pièce d’identité',
    DriverDocumentType.licence => 'Permis de conduire',
    DriverDocumentType.selfie => 'Photo de vous',
    DriverDocumentType.vehicleEvidence => 'Document du véhicule',
  };

  String get explanation => switch (this) {
    DriverDocumentType.identityDocument =>
      'Photographiez ou sélectionnez votre document d’identité.',
    DriverDocumentType.licence =>
      'Ajoutez une image ou un fichier de votre permis de conduire.',
    DriverDocumentType.selfie =>
      'Prenez une photo nette de votre visage, sans filtre.',
    DriverDocumentType.vehicleEvidence => 'Le projet prévoit un document pour le véhicule; son type exact reste à confirmer.',
  };

  bool get requiredByProject => this != DriverDocumentType.vehicleEvidence;
  bool get imageOnly => this == DriverDocumentType.selfie;
}

class LocalDriverDocument {
  const LocalDriverDocument({
    required this.name,
    required this.path,
    required this.sizeBytes,
    required this.extension,
  });

  final String name;
  final String path;
  final int sizeBytes;
  final String extension;

  bool get isImage =>
      const {'jpg', 'jpeg', 'png', 'webp', 'heic'}.contains(extension);
}

abstract final class DriverDocumentPolicy {
  static const maxSizeBytes = 10 * 1024 * 1024;
  static const acceptedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
    'pdf',
  };

  static String? validate({
    required DriverDocumentType type,
    required String extension,
    required int sizeBytes,
  }) {
    final normalizedExtension = extension.toLowerCase().replaceFirst('.', '');
    if (!acceptedExtensions.contains(normalizedExtension) ||
        (type.imageOnly && normalizedExtension == 'pdf')) {
      return type.imageOnly
          ? 'Choisissez une image JPG, PNG, WEBP ou HEIC pour ce document.'
          : 'Format non accepté. Choisissez une image ou un document PDF.';
    }
    if (sizeBytes > maxSizeBytes) {
      return 'Le fichier dépasse la limite de 10 Mo.';
    }
    return null;
  }
}

class DriverInformationDraft {
  const DriverInformationDraft({
    this.nationalIdNumber,
    this.licenceNumber,
    this.licenceExpiry,
    this.vehicleType,
    this.plateNumber,
    this.make,
    this.model,
    this.colour,
  });

  final String? nationalIdNumber;
  final String? licenceNumber;
  final DateTime? licenceExpiry;
  final String? vehicleType;
  final String? plateNumber;
  final String? make;
  final String? model;
  final String? colour;
}

class DriverPersonalInformation {
  const DriverPersonalInformation({
    required this.fullName,
    required this.phone,
    required this.language,
  });

  final String fullName;
  final String phone;
  final String language;
}
