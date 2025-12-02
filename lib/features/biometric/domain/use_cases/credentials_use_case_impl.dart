import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/credential_storage_port.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/credentials_use_case.dart';

/// Implementación de [CredentialsUseCase].
/// Delega todas las operaciones al CredentialStoragePort.
final class CredentialsUseCaseImpl implements CredentialsUseCase {
  final CredentialStoragePort _credentialStoragePort;

  CredentialsUseCaseImpl({required CredentialStoragePort credentialStoragePort})
    : _credentialStoragePort = credentialStoragePort;

  @override
  Future<Result<bool>> hasStoredCredentials() {
    return _credentialStoragePort.hasStoredCredentials();
  }

  @override
  Future<Result<String>> getStoredEmail() {
    return _credentialStoragePort.getStoredEmail();
  }

  @override
  Future<Result<void>> saveCredentials({
    required String email,
    required String password,
  }) {
    return _credentialStoragePort.saveCredentials(
      email: email,
      password: password,
    );
  }

  @override
  Future<Result<void>> clearCredentials() {
    return _credentialStoragePort.clearCredentials();
  }
}
