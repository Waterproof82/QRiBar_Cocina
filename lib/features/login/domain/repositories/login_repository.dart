import 'package:qribar_cocina/app/types/result.dart';

/// Repository contract for login operations.
///
/// This interface defines the contract for user authentication,
/// following the Repository pattern.
abstract interface class LoginRepository {
  /// Attempts to log in a user with the provided [email] and [password].
  ///
  /// Returns a [Future] that completes with a [Result<void>], indicating
  /// whether the login was successful or if an error occurred.
  Future<Result<void>> loginWithEmailAndPassword({
    required String email,
    required String password,
  });
}
