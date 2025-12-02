import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/value_objects/value_objects.dart';

/// 🔐 Port para autenticación biométrica.
/// Segregado - solo contiene métodos de autenticación (ISP).
abstract interface class BiometricAuthPort {
  /// Checks if biometric authentication is available on the device.
  Future<Result<bool>> canAuthenticateWithBiometrics();

  /// Attempts to authenticate the user using biometrics and, if successful,
  /// signs them into Firebase using stored credentials.
  Future<Result<void>> authenticateAndLogin({
    required String localizedReason,
    required BiometricAuthMessages messages,
  });
}
