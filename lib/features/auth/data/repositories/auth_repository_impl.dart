import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/token_storage_service.dart';
import '../../domain/entities/auth_tokens.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import 'package:dio/dio.dart';

/// التنفيذ الفعلي لعقد [AuthRepository]:
/// يربط مصدر البيانات البعيد بخدمة حفظ التوكن.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final TokenStorageService tokenStorage;

  const AuthRepositoryImpl(this.remoteDataSource, this.tokenStorage);

  @override
  Future<void> register(String email, String password) async {
    try {
      await remoteDataSource.register(email, password);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<AuthTokens> login(String email, String password) async {
    try {
      final tokens = await remoteDataSource.login(email, password);
      await tokenStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        expiresInSeconds: tokens.expiresIn,
        email: email,
      );
      return tokens;
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<AuthTokens> refreshToken(String refreshToken) async {
    try {
      final tokens = await remoteDataSource.refreshToken(refreshToken);
      await tokenStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        expiresInSeconds: tokens.expiresIn,
        email: tokenStorage.email,
      );
      return tokens;
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<Failure?> logout() async {
    await tokenStorage.clear();
    return null;
  }
}
