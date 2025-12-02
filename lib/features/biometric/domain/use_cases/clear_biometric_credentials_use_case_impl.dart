import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/credential_storage_port.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/clear_biometric_credentials_use_case.dart';

/// Concrete implementation of [ClearBiometricCredentialsUseCase].
final class ClearBiometricCredentialsUseCaseImpl
    implements ClearBiometricCredentialsUseCase {
  final CredentialStoragePort _credentialStoragePort;

  ClearBiometricCredentialsUseCaseImpl({
    required CredentialStoragePort credentialStoragePort,
  }) : _credentialStoragePort = credentialStoragePort;

  @override
  Future<Result<void>> call() {
    return _credentialStoragePort.clearCredentials();
  }
}
