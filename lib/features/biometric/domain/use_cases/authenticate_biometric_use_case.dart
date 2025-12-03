import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/value_objects/value_objects.dart';

/// Use Case interface for biometric authentication.
/// Segregated - only contains authentication methods (SRP).
abstract interface class AuthenticateBiometricUseCase {
  /// Checks if biometric authentication is possible (device support + enrollment).
  Future<Result<bool>> callCanAuthenticate();

  /// Executes the biometric authentication and subsequent Firebase login.
  Future<Result<void>> callAuthenticateAndLogin({
    required String localizedReason,
    required BiometricAuthMessages messages,
  });
}
