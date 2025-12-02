import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/biometric_auth_port.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/credential_storage_port.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/authenticate_biometric_use_case.dart';
import 'package:qribar_cocina/features/biometric/domain/value_objects/value_objects.dart';

/// Concrete implementation of [AuthenticateBiometricUseCase].
/// ✅ Ya NO depende de local_auth_android (Clean Architecture)
final class AuthenticateWithBiometricsUseCaseImpl
    implements AuthenticateBiometricUseCase {
  final BiometricAuthPort _biometricAuthPort;
  final CredentialStoragePort _credentialStoragePort;

  AuthenticateWithBiometricsUseCaseImpl({
    required BiometricAuthPort biometricAuthPort,
    required CredentialStoragePort credentialStoragePort,
  }) : _biometricAuthPort = biometricAuthPort,
       _credentialStoragePort = credentialStoragePort;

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

  @override
  Future<Result<bool>> hasStoredCredentials() {
    return _credentialStoragePort.hasStoredCredentials();
  }

  @override
  Future<Result<String>> getStoredEmail() {
    return _credentialStoragePort.getStoredEmail();
  }
}
