import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/credential_storage_port.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/save_biometric_credentials_use_case.dart';

/// Concrete implementation of [SaveBiometricCredentialsUseCase].
final class SaveBiometricCredentialsUseCaseImpl
    implements SaveBiometricCredentialsUseCase {
  final CredentialStoragePort _credentialStoragePort;

  SaveBiometricCredentialsUseCaseImpl({
    required CredentialStoragePort credentialStoragePort,
  }) : _credentialStoragePort = credentialStoragePort;

  @override
  Future<Result<void>> call({required String email, required String password}) {
    return _credentialStoragePort.saveCredentials(
      email: email,
      password: password,
    );
  }
}
