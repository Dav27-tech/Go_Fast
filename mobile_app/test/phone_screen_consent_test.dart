import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/features/authentication/application/auth_providers.dart';
import 'package:mobile_app/features/authentication/domain/auth_models.dart';
import 'package:mobile_app/features/authentication/presentation/phone_screen.dart';

void main() {
  testWidgets(
    'requires WhatsApp consent before requesting a registration OTP',
    (tester) async {
      final controller = _RecordingAuthController();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authControllerProvider.overrideWith(() => controller)],
          child: const MaterialApp(
            home: PhoneScreen(
              isRegistration: true,
              role: AccountRole.passenger,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField).first, 'Amani Example');
      await tester.enterText(find.byType(TextFormField).last, '+243991234567');
      await tester.ensureVisible(find.text('Recevoir un code'));
      await tester.tap(find.text('Recevoir un code'));
      await tester.pumpAndSettle();

      expect(controller.registrationRequests, 0);
      expect(
        find.text('Acceptez de recevoir le code de vérification par WhatsApp.'),
        findsOneWidget,
      );
    },
  );
}

class _RecordingAuthController extends AuthController {
  int registrationRequests = 0;

  @override
  Future<AuthUser?> build() async => null;

  @override
  Future<OtpRequestResult> requestRegistrationOtp(
    RegistrationRequest request,
  ) async {
    registrationRequests++;
    return const OtpRequestResult(
      expiresInSeconds: 300,
      resendAfterSeconds: 45,
    );
  }
}
