import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/network/api_client.dart';
import 'package:mobile_app/core/network/api_exception.dart';
import 'package:mobile_app/core/storage/session_storage.dart';
import 'package:mobile_app/features/authentication/application/auth_providers.dart';
import 'package:mobile_app/features/authentication/data/auth_repository.dart';
import 'package:mobile_app/features/authentication/domain/auth_models.dart';

void main() {
  group('Authentication API models and repository', () {
    test(
      'registers and verifies a passenger without creating a session',
      () async {
        final adapter = _QueueAdapter([
          _reply(202, {
            'data': {
              'status': 'otp_requested',
              'expiresInSeconds': 300,
              'resendAfterSeconds': 45,
            },
          }),
          _reply(201, {'data': _registeredUser('passenger')}),
        ]);
        final repository = AuthRepository(_dio(adapter));

        final requested = await repository.requestRegistrationOtp(
          const RegistrationRequest(
            fullName: 'Amani Example',
            phone: '+243991234567',
            role: AccountRole.passenger,
            whatsappOptIn: true,
          ),
        );
        final created = await repository.verifyRegistrationOtp(
          const OtpVerificationRequest(phone: '+243991234567', code: '123456'),
        );

        expect(requested.expiresInSeconds, 300);
        expect(created.role, AccountRole.passenger);
        expect(
          const RegistrationRequest(
            fullName: 'Amani Example',
            phone: '+243991234567',
            role: AccountRole.passenger,
            whatsappOptIn: true,
          ).toJson()['whatsappOptIn'],
          isTrue,
        );
        expect(adapter.paths, ['/v1/auth/otp/request', '/v1/auth/otp/verify']);
      },
    );

    test('login OTP request serializes explicit WhatsApp consent', () {
      const request = LoginRequest(phone: '+243991234567', whatsappOptIn: true);

      expect(request.toJson(), {
        'phone': '+243991234567',
        'whatsappOptIn': true,
      });
    });

    test('registers a driver with the server-provided driver role', () async {
      final adapter = _QueueAdapter([
        _reply(202, {
          'data': {
            'status': 'otp_requested',
            'expiresInSeconds': 300,
            'resendAfterSeconds': 45,
          },
        }),
        _reply(201, {'data': _registeredUser('driver')}),
      ]);
      final repository = AuthRepository(_dio(adapter));

      await repository.requestRegistrationOtp(
        const RegistrationRequest(
          fullName: 'Amani Driver',
          phone: '+243991234568',
          role: AccountRole.driver,
          whatsappOptIn: true,
        ),
      );
      final created = await repository.verifyRegistrationOtp(
        const OtpVerificationRequest(phone: '+243991234568', code: '654321'),
      );

      expect(created.role, AccountRole.driver);
      expect(adapter.paths.last, '/v1/auth/otp/verify');
    });

    test(
      'logs in and parses the authenticated role and session tokens',
      () async {
        final adapter = _QueueAdapter([
          _reply(202, {
            'data': {
              'status': 'otp_requested',
              'expiresInSeconds': 300,
              'resendAfterSeconds': 45,
            },
          }),
          _reply(200, {
            'data': {
              'user': _profile('driver'),
              'tokens': _tokens('access-a', 'refresh-a'),
            },
          }),
        ]);
        final repository = AuthRepository(_dio(adapter));

        await repository.requestLoginOtp(
          const LoginRequest(phone: '+243991234567', whatsappOptIn: true),
        );
        final session = await repository.verifyLoginOtp(
          const OtpVerificationRequest(phone: '+243991234567', code: '123456'),
        );

        expect(session.user.role, AccountRole.driver);
        expect(session.tokens.accessToken, 'access-a');
        expect(session.tokens.refreshToken, 'refresh-a');
      },
    );

    test(
      'logs in a passenger with the passenger role returned by the API',
      () async {
        final adapter = _QueueAdapter([
          _reply(200, {
            'data': {
              'user': _profile('passenger'),
              'tokens': _tokens('passenger-access', 'passenger-refresh'),
            },
          }),
        ]);
        final session = await AuthRepository(_dio(adapter)).verifyLoginOtp(
          const OtpVerificationRequest(phone: '+243991234567', code: '123456'),
        );

        expect(session.user.role, AccountRole.passenger);
        expect(session.tokens.accessToken, 'passenger-access');
      },
    );

    test(
      'updates only full name and language through the current-user profile',
      () async {
        const request = UpdateProfileRequest(
          fullName: 'Amani Bahati',
          language: 'en',
        );
        final adapter = _QueueAdapter([
          _reply(200, {
            'data': {
              ..._profile('passenger'),
              'fullName': 'Amani Bahati',
              'language': 'en',
            },
          }),
        ]);
        final updated = await AuthRepository(_dio(adapter))
            .updateCurrentUser(request);

        expect(request.toJson(), {
          'fullName': 'Amani Bahati',
          'language': 'en',
        });
        expect(adapter.paths, ['/v1/users/me']);
        expect(updated.fullName, 'Amani Bahati');
        expect(updated.language, 'en');
      },
    );

    test(
      'refresh parses rotated token pair and logout clears secure values',
      () async {
        final adapter = _QueueAdapter([
          _reply(200, {
            'data': {
              'user': _profile('passenger'),
              'tokens': _tokens('access-b', 'refresh-b'),
            },
          }),
        ]);
        final repository = AuthRepository(_dio(adapter));
        final session = await repository.refresh(
          const RefreshTokenRequest('refresh-a'),
        );
        final storage = _MemorySessionStorage()
          ..accessToken = session.tokens.accessToken
          ..refreshToken = session.tokens.refreshToken;

        expect(session.tokens.refreshToken, isNot('refresh-a'));
        await storage.clear();
        expect(storage.accessToken, isNull);
        expect(storage.refreshToken, isNull);
      },
    );

    test('invalid credentials are represented as an authentication error', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/v1/auth/login/verify'),
        response: Response(
          requestOptions: RequestOptions(path: '/v1/auth/login/verify'),
          statusCode: 401,
          data: {
            'error': {
              'code': 'AUTHENTICATION_FAILED',
              'message': 'Unable to authenticate',
            },
          },
        ),
        type: DioExceptionType.badResponse,
      );

      expect(
        ApiException.fromDio(exception).message,
        contains('compte non autorisé'),
      );
      final validationError = ApiException.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/v1/auth/otp/request'),
          response: Response(
            requestOptions: RequestOptions(path: '/v1/auth/otp/request'),
            statusCode: 400,
            data: {
              'error': {
                'code': 'VALIDATION_ERROR',
                'message': 'Invalid payload',
              },
            },
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(
        ApiException.fromError(
          DioException(
            requestOptions: RequestOptions(path: '/v1/auth/otp/request'),
            error: validationError,
          ),
        )?.message,
        'Vérifiez les informations saisies.',
      );
    });

    test('rejects a pending driver login and maps an expired OTP', () async {
      final adapter = _QueueAdapter([
        _reply(401, {
          'error': {
            'code': 'AUTHENTICATION_FAILED',
            'message': 'Unable to authenticate',
          },
        }),
        _reply(410, {
          'error': {'code': 'OTP_EXPIRED', 'message': 'expired'},
        }),
      ]);
      final repository = AuthRepository(_dio(adapter));

      final pendingDriverFailure = await _capture(
        () => repository.verifyLoginOtp(
          const OtpVerificationRequest(phone: '+243991234568', code: '123456'),
        ),
      );
      final expiredOtpFailure = await _capture(
        () => repository.verifyRegistrationOtp(
          const OtpVerificationRequest(phone: '+243991234567', code: '123456'),
        ),
      );

      expect(pendingDriverFailure, isA<DioException>());
      expect(
        ApiException.fromDio(pendingDriverFailure as DioException).message,
        contains('compte non autorisé'),
      );
      expect(
        ApiException.fromDio(expiredOtpFailure as DioException).message,
        contains('a expiré'),
      );
    });

    test(
      'logout clears an active session through the auth controller',
      () async {
        final storage = _MemorySessionStorage()
          ..accessToken = 'access-a'
          ..refreshToken = 'refresh-a';
        final container = ProviderContainer(
          overrides: [
            sessionStorageProvider.overrideWithValue(storage),
            authControllerProvider.overrideWith(
              () => _FakeAuthController(
                const AuthUser(
                  id: 'p1',
                  fullName: 'Amani',
                  role: AccountRole.passenger,
                ),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(authControllerProvider.notifier).logout();

        expect(storage.accessToken, isNull);
        expect(storage.refreshToken, isNull);
        expect(container.read(authControllerProvider).asData?.value, isNull);
      },
    );
  });

  test(
    'attaches access token, rotates on 401, retries, and saves both tokens',
    () async {
      final storage = _MemorySessionStorage()
        ..accessToken = 'expired-access'
        ..refreshToken = 'refresh-a';
      final expiredEvents = SessionExpiredEvents();
      var expired = 0;
      expiredEvents.addListener(() => expired++);
      final adapter = _QueueAdapter([
        _reply(401, {
          'error': {'code': 'TOKEN_EXPIRED', 'message': 'expired'},
        }),
        _reply(200, {
          'data': {
            'user': _profile('passenger'),
            'tokens': _tokens('access-b', 'refresh-b'),
          },
        }),
        _reply(200, {
          'data': _profile('passenger'),
        }, requireAuthorization: 'Bearer access-b'),
      ]);
      final dio = _dio(adapter);
      dio.interceptors.add(SessionInterceptor(dio, storage, expiredEvents));

      final response = await dio.get<Map<String, dynamic>>('/v1/users/me');

      expect(response.statusCode, 200);
      expect(adapter.paths, [
        '/v1/users/me',
        '/v1/auth/refresh',
        '/v1/users/me',
      ]);
      expect(adapter.authorization.first, 'Bearer expired-access');
      expect(adapter.authorization.last, 'Bearer access-b');
      expect(storage.accessToken, 'access-b');
      expect(storage.refreshToken, 'refresh-b');
      expect(expired, 0);
    },
  );

  test(
    'clears a session and publishes expiration when refresh is rejected',
    () async {
      final storage = _MemorySessionStorage()
        ..accessToken = 'expired-access'
        ..refreshToken = 'refresh-expired';
      final expiredEvents = SessionExpiredEvents();
      var expired = 0;
      expiredEvents.addListener(() => expired++);
      final adapter = _QueueAdapter([
        _reply(401, {
          'error': {'code': 'TOKEN_EXPIRED', 'message': 'expired'},
        }),
        _reply(401, {
          'error': {'code': 'INVALID_REFRESH_TOKEN', 'message': 'expired'},
        }),
      ]);
      final dio = _dio(adapter);
      dio.interceptors.add(SessionInterceptor(dio, storage, expiredEvents));

      try {
        await dio.get('/v1/users/me');
        fail('Expected the request to fail after refresh rejection.');
      } on DioException {
        // The protected request remains unauthorized after refresh is rejected.
      }

      expect(storage.accessToken, isNull);
      expect(storage.refreshToken, isNull);
      expect(expired, 1);
    },
  );
}

Future<Object> _capture(Future<Object?> Function() operation) async {
  try {
    await operation();
    return StateError('Expected request failure.');
  } catch (error) {
    return error;
  }
}

Dio _dio(HttpClientAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://test.gofast.local'))
      ..httpClientAdapter = adapter;

_QueuedReply _reply(
  int status,
  Map<String, dynamic> body, {
  String? requireAuthorization,
}) => _QueuedReply(status, body, requireAuthorization: requireAuthorization);

Map<String, dynamic> _profile(String role) => {
  'id': 'user-1',
  'fullName': 'Amani Example',
  'phone': '+243991234567',
  'email': null,
  'language': 'fr',
  'role': role,
  'status': 'active',
};

Map<String, dynamic> _registeredUser(String role) => {
  'id': 'user-1',
  'fullName': 'Amani Example',
  'phone': '+243991234567',
  'language': 'fr',
  'accountType': role,
  'status': 'active',
  'driverVerificationStatus': role == 'driver' ? 'pending' : null,
};

Map<String, dynamic> _tokens(String access, String refresh) => {
  'accessToken': access,
  'refreshToken': refresh,
  'tokenType': 'Bearer',
  'expiresIn': 900,
  'refreshExpiresIn': 2592000,
};

class _QueuedReply {
  const _QueuedReply(this.status, this.body, {this.requireAuthorization});
  final int status;
  final Map<String, dynamic> body;
  final String? requireAuthorization;
}

class _QueueAdapter implements HttpClientAdapter {
  _QueueAdapter(this._replies);
  final List<_QueuedReply> _replies;
  final paths = <String>[];
  final authorization = <String?>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    authorization.add(options.headers['Authorization'] as String?);
    final reply = _replies.removeAt(0);
    if (reply.requireAuthorization != null &&
        options.headers['Authorization'] != reply.requireAuthorization) {
      return ResponseBody.fromString(
        jsonEncode({
          'error': {'code': 'AUTHENTICATION_FAILED', 'message': 'Invalid'},
        }),
        401,
      );
    }
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _MemorySessionStorage implements SessionStorage {
  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> readAccessToken() async => accessToken;
  @override
  Future<String?> readRefreshToken() async => refreshToken;
  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
  }
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._user);
  final AuthUser _user;

  @override
  Future<AuthUser?> build() async => _user;
}
