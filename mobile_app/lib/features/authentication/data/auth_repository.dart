import 'package:dio/dio.dart';

import '../domain/auth_models.dart';

class AuthRepository {
  const AuthRepository(this._dio);
  final Dio _dio;

  static final _publicOptions = Options(
    extra: {'skipAccessToken': true, 'skipSessionRefresh': true},
  );

  Future<OtpRequestResult> requestRegistrationOtp(
    RegistrationRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/otp/request',
      data: request.toJson(),
      options: _publicOptions,
    );
    return OtpRequestResult.fromJson(_data(response.data));
  }

  Future<AuthUser> verifyRegistrationOtp(OtpVerificationRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/otp/verify',
      data: request.toJson(),
      options: _publicOptions,
    );
    return AuthUser.fromJson(_data(response.data));
  }

  Future<OtpRequestResult> requestLoginOtp(LoginRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/login/request',
      data: request.toJson(),
      options: _publicOptions,
    );
    return OtpRequestResult.fromJson(_data(response.data));
  }

  Future<AuthSession> verifyLoginOtp(OtpVerificationRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/login/verify',
      data: request.toJson(),
      options: _publicOptions,
    );
    return AuthSession.fromJson(_data(response.data));
  }

  Future<AuthSession> refresh(RefreshTokenRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/refresh',
      data: request.toJson(),
      options: Options(
        extra: const {'skipSessionRefresh': true, 'skipAccessToken': true},
      ),
    );
    return AuthSession.fromJson(_data(response.data));
  }

  Future<AuthUser> getCurrentUser() async {
    final response = await _dio.get<Map<String, dynamic>>('/v1/users/me');
    return AuthUser.fromJson(_data(response.data));
  }

  Future<AuthUser> updateCurrentUser(UpdateProfileRequest request) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/v1/users/me',
      data: request.toJson(),
    );
    return AuthUser.fromJson(_data(response.data));
  }

  static Map<String, dynamic> _data(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! Map) throw const FormatException('Réponse reçue invalide.');
    return Map<String, dynamic>.from(data);
  }
}
