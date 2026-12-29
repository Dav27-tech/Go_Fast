import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  static ApiException? fromError(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final cause = error.error;
      if (cause is ApiException) return cause;
    }
    return null;
  }

  factory ApiException.fromDio(DioException error) {
    final body = error.response?.data;
    final details = body is Map ? body['error'] : null;
    final payload = details is Map ? details : const <Object?, Object?>{};
    final code = payload['code'] as String?;
    return ApiException(
      _messageFor(code, error.response?.statusCode) ??
          payload['message'] as String? ??
          _fallbackMessage(error),
      statusCode: error.response?.statusCode,
      code: code,
    );
  }

  static String? _messageFor(String? code, int? statusCode) => switch (code) {
    'VALIDATION_ERROR' => 'Vérifiez les informations saisies.',
    'PHONE_ALREADY_REGISTERED' =>
      'Un compte existe déjà avec ce numéro. Essayez de vous connecter.',
    'OTP_INVALID' => 'Le code saisi est incorrect.',
    'OTP_EXPIRED' => 'Ce code a expiré. Demandez-en un nouveau.',
    'OTP_ATTEMPTS_EXCEEDED' => 'Trop de tentatives. Demandez un nouveau code.',
    'OTP_RESEND_TOO_SOON' =>
      'Veuillez patienter avant de demander un autre code.',
    'OTP_REQUEST_LIMIT_EXCEEDED' => 'Trop de demandes. Réessayez plus tard.',
    'OTP_DELIVERY_UNAVAILABLE' =>
      'L’envoi des codes n’est pas disponible actuellement.',
    'AUTHENTICATION_FAILED' =>
      'Numéro ou code incorrect, ou compte non autorisé à se connecter.',
    'INVALID_REFRESH_TOKEN' =>
      'Votre session a expiré. Connectez-vous à nouveau.',
    'AUTH_TOKEN_STORE_UNAVAILABLE' =>
      'Le service est temporairement indisponible.',
    'INTERNAL_SERVER_ERROR' =>
      'Une erreur du serveur est survenue. Réessayez plus tard.',
    _ => switch (statusCode) {
      429 => 'Trop de demandes. Réessayez plus tard.',
      int status when status >= 500 =>
        'Le service est temporairement indisponible. Réessayez plus tard.',
      _ => null,
    },
  };

  static String _fallbackMessage(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout || DioExceptionType.receiveTimeout =>
      'Le serveur met trop de temps à répondre.',
    DioExceptionType.connectionError => 'Impossible de joindre le serveur.',
    _ => 'Une erreur est survenue. Réessayez.',
  };

  @override
  String toString() => message;
}
