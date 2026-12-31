import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../models/auth_tokens_model.dart';

/// مصدر بيانات المصادقة البعيد — ينفذ طلبات HTTP الفعلية.
abstract class AuthRemoteDataSource {
  Future<void> register(String email, String password);
  Future<AuthTokensModel> login(String email, String password);
  Future<AuthTokensModel> refreshToken(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;
  const AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<void> register(String email, String password) async {
    try {
      await dio.post<void>(
        ApiConstants.registerEndpoint,
        data: {'email': email, 'password': password},
      );
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<AuthTokensModel> login(String email, String password) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConstants.loginEndpoint,
        data: {'email': email, 'password': password},
      );
      final data = response.data ?? const <String, dynamic>{};
      return AuthTokensModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<AuthTokensModel> refreshToken(String refreshToken) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConstants.refreshEndpoint,
        data: {'refreshToken': refreshToken},
      );
      final data = response.data ?? const <String, dynamic>{};
      return AuthTokensModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }
}
