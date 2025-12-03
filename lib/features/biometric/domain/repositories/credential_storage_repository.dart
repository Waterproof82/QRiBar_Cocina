import 'package:qribar_cocina/app/types/result.dart';

/// 💾 Repository contract for secure credential management.
/// Segregated from BiometricAuthRepository (ISP - Interface Segregation Principle).
abstract interface class CredentialStorageRepository {
  /// Checks if there are stored credentials.
  Future<Result<bool>> hasStoredCredentials();

  /// Gets the stored email.
  Future<Result<String>> getStoredEmail();

  /// Gets the stored password.
  Future<Result<String>> getStoredPassword();

  /// Saves credentials securely.
  Future<Result<void>> saveCredentials({
    required String email,
    required String password,
  });

  /// Clears stored credentials.
  Future<Result<void>> clearCredentials();
}
