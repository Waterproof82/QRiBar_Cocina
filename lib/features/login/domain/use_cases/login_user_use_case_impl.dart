import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/login/domain/repositories/login_repository.dart';
import 'package:qribar_cocina/features/login/domain/use_cases/login_user_use_case.dart';

/// Concrete implementation of [LoginUserUseCase] use case.
///
/// This class provides the business logic for user login,
/// delegating the actual authentication process to [LoginRepository].
final class LoginUserUseCaseImpl implements LoginUserUseCase {
  /// The repository for login operations.
  final LoginRepository _loginRepository;

  /// Creates an instance of [LoginUserUseCaseImpl].
  ///
  /// Requires a [loginRepository] to interact with the data layer.
  const LoginUserUseCaseImpl(this._loginRepository);

  @override
  Future<Result<void>> call({
    required String email,
    required String password,
  }) async {
    return _loginRepository.loginWithEmailAndPassword(
      email: email,
      password: password,
    );
  }
}
