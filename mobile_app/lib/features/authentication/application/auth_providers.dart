import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/auth_repository.dart';
import '../domain/auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthUser?>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    final expiredEvents = ref.watch(sessionExpiredEventsProvider);
    void handleExpired() => state = const AsyncData(null);
    expiredEvents.addListener(handleExpired);
    ref.onDispose(() => expiredEvents.removeListener(handleExpired));

    final storage = ref.read(sessionStorageProvider);
    final token = await storage.readAccessToken();
    if (token == null || token.isEmpty) {
      final refreshToken = await storage.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return null;
      try {
        final refreshed = await ref
            .read(authRepositoryProvider)
            .refresh(RefreshTokenRequest(refreshToken));
        await storage.saveTokens(
          accessToken: refreshed.tokens.accessToken,
          refreshToken: refreshed.tokens.refreshToken,
        );
        final profile = await ref.read(authRepositoryProvider).getCurrentUser();
        if (profile.id != refreshed.user.id ||
            profile.role != refreshed.user.role) {
          throw const FormatException(
            'Le rôle reçu ne correspond pas au profil du compte.',
          );
        }
        return profile;
      } catch (_) {
        await storage.clear();
        return null;
      }
    }
    try {
      final repository = ref.read(authRepositoryProvider);
      final profile = await repository.getCurrentUser();
      if (profile.role != AccountRole.driver) return profile;

      // The current profile endpoint omits driver verification status. A
      // successful refresh is the backend's current eligibility check.
      final refreshToken = await storage.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        await storage.clear();
        return null;
      }
      try {
        final refreshed = await repository.refresh(
          RefreshTokenRequest(refreshToken),
        );
        if (refreshed.user.id != profile.id ||
            refreshed.user.role != AccountRole.driver) {
          await storage.clear();
          return null;
        }
        await storage.saveTokens(
          accessToken: refreshed.tokens.accessToken,
          refreshToken: refreshed.tokens.refreshToken,
        );
        return profile;
      } catch (_) {
        await storage.clear();
        return null;
      }
    } on FormatException {
      await storage.clear();
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<OtpRequestResult> requestRegistrationOtp(
    RegistrationRequest request,
  ) => ref.read(authRepositoryProvider).requestRegistrationOtp(request);

  Future<AuthUser> verifyRegistrationOtp(OtpVerificationRequest request) =>
      ref.read(authRepositoryProvider).verifyRegistrationOtp(request);

  Future<OtpRequestResult> requestLoginOtp(LoginRequest request) =>
      ref.read(authRepositoryProvider).requestLoginOtp(request);

  Future<void> verifyLoginOtp(OtpVerificationRequest request) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = ref.read(authRepositoryProvider);
      final session = await repository.verifyLoginOtp(request);
      final storage = ref.read(sessionStorageProvider);
      await storage.saveTokens(
        accessToken: session.tokens.accessToken,
        refreshToken: session.tokens.refreshToken,
      );
      try {
        final profile = await repository.getCurrentUser();
        if (profile.id != session.user.id ||
            profile.role != session.user.role) {
          throw const FormatException(
            'Le rôle reçu ne correspond pas au profil du compte.',
          );
        }
        return profile;
      } catch (_) {
        await storage.clear();
        rethrow;
      }
    });
    state = result;
    if (result.hasError) {
      state = const AsyncData(null);
      Error.throwWithStackTrace(result.error!, result.stackTrace!);
    }
  }

  Future<void> logout() async {
    await ref.read(sessionStorageProvider).clear();
    state = const AsyncData(null);
  }

  Future<AuthUser> updateProfile(UpdateProfileRequest request) async {
    final current = state.asData?.value;
    if (current == null) {
      throw const FormatException('Aucun profil authentifié.');
    }
    final updated = await ref
        .read(authRepositoryProvider)
        .updateCurrentUser(request);
    if (updated.id != current.id || updated.role != current.role) {
      throw const FormatException(
        'La réponse du profil ne correspond pas au compte.',
      );
    }
    state = AsyncData(updated);
    return updated;
  }
}
