import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import '../services/token_storage_service.dart';
import 'interceptors/auth_interceptor.dart';

/// مصنع عميل Dio المركزي للتطبيق.
///
/// يُنشئ نسخة واحدة (Singleton عبر GetX) مضبوطة بـ:
/// - `baseUrl` من [ApiConstants].
/// - مهلات اتصال واضحة.
/// - [AuthInterceptor] لإرفاق التوكن وتجديده تلقائياً.
/// - LogInterceptor في وضع التطوير فقط.
class DioClient {
  DioClient(this._tokenStorage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
        headers: const {
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(AuthInterceptor(_tokenStorage, _dio));

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: false,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
        ),
      );
    }
  }

  final TokenStorageService _tokenStorage;

  late final Dio _dio;

  Dio get dio => _dio;
}
