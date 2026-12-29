import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/features/driver_onboarding/data/unavailable_driver_onboarding_repository.dart';
import 'package:mobile_app/features/driver_onboarding/domain/driver_onboarding_models.dart';
import 'package:mobile_app/features/driver_onboarding/domain/driver_onboarding_repository.dart';

void main() {
  test(
    'registration pending maps to an incomplete application, not review',
    () {
      final info = DriverVerificationInfo.fromApi({
        'driverVerificationStatus': 'pending',
      });

      expect(info.state, DriverVerificationState.incompleteApplication);
      expect(info.rejectionReason, isNull);
      expect(info.reviewedAt, isNull);
    },
  );

  test('review states and any explanation require backend fields', () {
    final approved = DriverVerificationInfo.fromApi({
      'verificationStatus': 'approved',
    });
    final rejected = DriverVerificationInfo.fromApi({
      'verificationStatus': 'rejected',
      'rejectionReason': 'Document illisible',
      'reviewedAt': '2026-12-01T10:00:00.000Z',
    });

    expect(approved.state, DriverVerificationState.approved);
    expect(approved.rejectionReason, isNull);
    expect(approved.reviewedAt, isNull);
    expect(rejected.state, DriverVerificationState.rejected);
    expect(rejected.rejectionReason, 'Document illisible');
    expect(rejected.reviewedAt, DateTime.parse('2026-12-01T10:00:00.000Z'));
  });

  test(
    'document policy accepts supported files and explains rejected ones',
    () {
      expect(
        DriverDocumentPolicy.validate(
          type: DriverDocumentType.identityDocument,
          extension: 'pdf',
          sizeBytes: 1024,
        ),
        isNull,
      );
      expect(
        DriverDocumentPolicy.validate(
          type: DriverDocumentType.selfie,
          extension: 'pdf',
          sizeBytes: 1024,
        ),
        contains('image JPG'),
      );
      expect(
        DriverDocumentPolicy.validate(
          type: DriverDocumentType.licence,
          extension: 'docx',
          sizeBytes: 1024,
        ),
        contains('Format non accepté'),
      );
      expect(
        DriverDocumentPolicy.validate(
          type: DriverDocumentType.licence,
          extension: 'jpg',
          sizeBytes: DriverDocumentPolicy.maxSizeBytes + 1,
        ),
        contains('10 Mo'),
      );
    },
  );

  test(
    'unavailable repository reports that no upload service exists',
    () async {
      const repository = DriverOnboardingRepositoryImpl(
        UnavailableDriverOnboardingDataSource(),
      );

      await expectLater(
        repository.uploadDocument(
          DriverDocumentType.identityDocument,
          const LocalDriverDocument(
            name: 'identity.jpg',
            path: '/temporary/identity.jpg',
            sizeBytes: 1024,
            extension: 'jpg',
          ),
        ),
        throwsA(isA<DriverOnboardingUnavailableException>()),
      );
    },
  );
}
