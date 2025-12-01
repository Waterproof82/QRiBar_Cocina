import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/login/domain/ports/login_port.dart';
import 'package:qribar_cocina/features/login/domain/use_cases/login_use_case.dart';

/// A final class that implements the [LoginUseCase] abstract class.
///
/// This concrete implementation provides the business logic for user login,
/// delegating the actual authentication process to a [LoginPort].
/// It is marked as `final` to prevent external extension, ensuring this
/// specific implementation remains definitive.
final class LoginUseCaseImpl implements LoginUseCase {
  /// The port for the login, used to perform authentication operations.
  final LoginPort _loginPort;

  /// Creates a constant instance of [LoginUseCaseImpl].
  ///
  /// Requires a [loginPort] to interact with the data layer.
  const LoginUseCaseImpl(this._loginPort);

  @override
  /// Executes the login operation with the provided [email] and [password].
  ///
  /// This method calls the `loginWithEmailAndPassword` method on the
  /// injected [LoginPort] and returns its [Result].
  /// It acts as an intermediary, applying any necessary domain-specific
  /// logic or validations before or after the port call (though
  /// none are explicitly shown here).
  Future<Result<void>> call({
    required String email,
    required String password,
  }) async {
    // Delegates the login call to the port.
    final result = await _loginPort.loginWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result;
  }
}
