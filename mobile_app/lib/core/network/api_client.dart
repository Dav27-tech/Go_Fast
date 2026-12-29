import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/session_storage.dart';
import 'api_exception.dart';

final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => SecureSessionStorage(),
);

class SessionExpiredEvents extends ChangeNotifier {
  void notifyExpired() => notifyListeners();
}

final sessionExpiredEventsProvider = Provider<SessionExpiredEvents>((ref) {
  final events = SessionExpiredEvents();
  ref.onDispose(events.dispose);
  return events;
});

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(sessionStorageProvider);
  final expiredEvents = ref.watch(sessionExpiredEventsProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      contentType: Headers.jsonContentType,
      headers: const {'Accept': 'application/json'},
    ),
  );
  dio.interceptors.add(SessionInterceptor(dio, storage, expiredEvents));
  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) => handler.reject(
        DioException(
          requestOptions: error.requestOptions,
          response: error.response,
          type: error.type,
          error: error.error is ApiException
              ? error.error
              : ApiException.fromDio(error),
        ),
      ),
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

class SessionInterceptor extends Interceptor {
  SessionInterceptor(this._dio, this._storage, this._expiredEvents);
  final Dio _dio;
  final SessionStorage _storage;
  final SessionExpiredEvents _expiredEvents;
  Future<String?>? _refreshInProgress;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAccessToken'] != true) {
      final accessToken = await _storage.readAccessToken();
      if (accessToken != null && accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        request.extra['skipSessionRefresh'] == true ||
        request.extra['sessionRetried'] == true ||
        request.extra['skipAccessToken'] == true) {
      handler.next(err);
      return;
    }

    try {
      final token = await (_refreshInProgress ??= _refreshAccessToken());
      if (token == null) {
        handler.next(err);
        return;
      }
      request.extra['sessionRetried'] = true;
      request.headers['Authorization'] = 'Bearer $token';
      handler.resolve(await _dio.fetch<dynamic>(request));
    } catch (_) {
      handler.next(err);
    } finally {
      _refreshInProgress = null;
    }
  }

  Future<String?> _refreshAccessToken() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _expireSession();
      return null;
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/v1/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(
          extra: const {'skipSessionRefresh': true, 'skipAccessToken': true},
        ),
      );
      final data = response.data?['data'];
      final tokens = data is Map ? data['tokens'] : null;
      if (tokens is! Map ||
          tokens['accessToken'] is! String ||
          tokens['refreshToken'] is! String) {
        throw const FormatException('Réponse de renouvellement invalide.');
      }
      final accessToken = tokens['accessToken'] as String;
      await _storage.saveTokens(
        accessToken: accessToken,
        refreshToken: tokens['refreshToken'] as String,
      );
      return accessToken;
    } catch (_) {
      await _expireSession();
      return null;
    }
  }

  Future<void> _expireSession() async {
    await _storage.clear();
    _expiredEvents.notifyExpired();
  }
}
