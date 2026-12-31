import '../../../../core/errors/failures.dart';
import '../entities/auth_tokens.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  final String email;
  final String password;
  const LoginParams({required this.email, required this.password});
}

class LoginUseCase {
  final AuthRepository repository;
  const LoginUseCase(this.repository);

  Future<AuthTokens> call(LoginParams params) {
    return repository.login(params.email, params.password);
  }
}

/// إعادة تصدير مريحة لتجنب استيراد منفصل في الطبقات العليا.
typedef LoginFailure = Failure;
