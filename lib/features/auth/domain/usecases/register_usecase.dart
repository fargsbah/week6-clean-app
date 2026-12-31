import '../repositories/auth_repository.dart';

class RegisterParams {
  final String email;
  final String password;
  const RegisterParams({required this.email, required this.password});
}

class RegisterUseCase {
  final AuthRepository repository;
  const RegisterUseCase(this.repository);

  Future<void> call(RegisterParams params) {
    return repository.register(params.email, params.password);
  }
}
