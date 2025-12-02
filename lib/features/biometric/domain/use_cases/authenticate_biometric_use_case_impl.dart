import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/biometric_auth_port.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/authenticate_biometric_use_case.dart';
import 'package:qribar_cocina/features/biometric/domain/value_objects/value_objects.dart';

/// Implementación de [AuthenticateBiometricUseCase].
/// Segregado - solo usa BiometricAuthPort (SRP).
final class AuthenticateBiometricUseCaseImpl
    implements AuthenticateBiometricUseCase {
  final BiometricAuthPort _biometricAuthPort;

  AuthenticateBiometricUseCaseImpl({
    required BiometricAuthPort biometricAuthPort,
  }) : _biometricAuthPort = biometricAuthPort;

  @override
  Future<Result<bool>> callCanAuthenticate() {
    return _biometricAuthPort.canAuthenticateWithBiometrics();
  }

  @override
  Future<Result<void>> callAuthenticateAndLogin({
    required String localizedReason,
    required BiometricAuthMessages messages,
  }) {
    return _biometricAuthPort.authenticateAndLogin(
      localizedReason: localizedReason,
      messages: messages,
    );
  }
}
