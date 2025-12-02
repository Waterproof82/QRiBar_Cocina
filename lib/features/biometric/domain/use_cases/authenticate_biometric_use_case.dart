import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/value_objects/value_objects.dart';

/// Abstract contract for the use case that orchestrates biometric authentication and login.
/// ✅ Ya NO depende de local_auth_android (Clean Architecture)
abstract interface class AuthenticateBiometricUseCase {
  /// Checks if biometric authentication is possible (device support + enrollment).
  Future<Result<bool>> callCanAuthenticate();

  /// Executes the biometric authentication and subsequent Firebase login.
  Future<Result<void>> callAuthenticateAndLogin({
    required String localizedReason,
    required BiometricAuthMessages messages,
  });

  /// Checks if biometric credentials (e.g., email/password) are stored locally.
  Future<Result<bool>> hasStoredCredentials();

  /// Retrieves the email of the user stored locally with biometric credentials.
  Future<Result<String>> getStoredEmail();
}
