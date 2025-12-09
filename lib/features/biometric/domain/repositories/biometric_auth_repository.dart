import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/value_objects/value_objects.dart';

/// 🔐 Repository contract for biometric authentication.
/// Segregated - only contains authentication methods (ISP).
abstract interface class BiometricAuthRepository {
  /// Checks if biometric authentication is available on the device.
  Future<Result<bool>> canAuthenticateWithBiometrics();

  /// Attempts to authenticate the user using biometrics and, if successful,
  /// signs them into Firebase using stored credentials.
  Future<Result<void>> authenticateAndLogin({
    required String localizedReason,
    required BiometricAuthMessages messages,
  });
}
