import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../constants/api_constants.dart';
import '../../services/token_storage_service.dart';

/// Interceptor خاص بالمصادقة:
///
/// 1. يرفق ترويسة `Authorization: Bearer <token>` بكل طلب
///    باستخدام التوكن المحفوظ في [TokenStorageService].
/// 2. عند رد الخادم بـ `401` يحاول تجديد التوكن عبر `/refresh`
///    مرة واحدة فقط، ثم يعيد تنفيذ الطلب الأصلي بالتوكن الجديد.
/// 3. إذا فشل التجديد يمسح الجلسة ويحوّل المستخدم لشاشة الدخول.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage, this._dio);

  final TokenStorageService _tokenStorage;
  final Dio _dio;

  /// مفتاح في `extra` لتخطي إرفاق التوكن وتجديده (طلب الـ Refresh نفسه).
  static const String skipAuthKey = 'skipAuthRefresh';

  /// مفتاح في `extra` لمنع حلقة إعادة المحاولة اللانهائية.
  static const String retryKey = 'isRetryRequest';

  bool _isRefreshing = false;
  final List<Completer<String?>> _refreshWaiters = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[skipAuthKey] != true) {
      final token = _tokenStorage.accessToken;
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final statusCode = err.response?.statusCode;

    final shouldRetry = statusCode == 401 &&
        options.extra[skipAuthKey] != true &&
        options.extra[retryKey] != true;

    if (!shouldRetry) {
      handler.next(err);
      return;
    }

    final newToken = await _refreshAccessToken();
    if (newToken == null) {
      handler.next(err);
      return;
    }

    options.headers['Authorization'] = 'Bearer $newToken';
    options.extra[retryKey] = true;
    try {
      final response = await _dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// يجدد التوكن عبر `/refresh`، مع انتظار الطلبات المتزامنة لنفس النتيجة.
  Future<String?> _refreshAccessToken() async {
    final refreshToken = _tokenStorage.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return null;

    if (_isRefreshing) {
      final completer = Completer<String?>();
      _refreshWaiters.add(completer);
      return completer.future;
    }

    _isRefreshing = true;
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.refreshEndpoint,
        data: {'refreshToken': refreshToken},
        options: Options(extra: {skipAuthKey: true}),
      );

      final data = response.data ?? const <String, dynamic>{};
      final newAccessToken = data['accessToken'] as String?;
      if (newAccessToken == null || newAccessToken.isEmpty) {
        throw Exception('Refresh response missing accessToken');
      }
      final newRefreshToken = data['refreshToken'] as String? ?? refreshToken;
      final expiresIn = (data['expiresIn'] as num?)?.toInt() ?? 3600;

      await _tokenStorage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
        expiresInSeconds: expiresIn,
      );

      for (final waiter in _refreshWaiters) {
        waiter.complete(newAccessToken);
      }
      return newAccessToken;
    } catch (_) {
      await _tokenStorage.clear();
      for (final waiter in _refreshWaiters) {
        waiter.complete(null);
      }
      _redirectToLogin();
      return null;
    } finally {
      _refreshWaiters.clear();
      _isRefreshing = false;
    }
  }

  void _redirectToLogin() {
    try {
      if (Get.context != null) {
        Get.offAllNamed(AppRoutes.login);
      }
    } catch (_) {
      // خارج سياق واجهة (مثل الاختبارات) — يتم تجاهل التنقل.
    }
  }
}
