import '../../../../core/errors/failures.dart';
import '../entities/auth_tokens.dart';

/// عقد طبقة الـ Domain للمصادقة.
/// التنفيذ الفعلي موجود في طبقة الـ Data.
abstract class AuthRepository {
  Future<void> register(String email, String password);

  Future<AuthTokens> login(String email, String password);

  Future<AuthTokens> refreshToken(String refreshToken);

  /// ترجع Failure أو null عند النجاح (نمط Either مبسط بدون حزم خارجية).
  Future<Failure?> logout();
}
