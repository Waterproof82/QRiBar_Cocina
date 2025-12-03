import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/repositories/credential_storage_repository.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/credentials_use_case.dart';

/// Implementation of [CredentialsUseCase].
/// Delegates all operations to CredentialStorageRepository.
final class CredentialsUseCaseImpl implements CredentialsUseCase {
  final CredentialStorageRepository _credentialStorageRepository;

  CredentialsUseCaseImpl({
    required CredentialStorageRepository credentialStorageRepository,
  }) : _credentialStorageRepository = credentialStorageRepository;

  @override
  Future<Result<bool>> hasStoredCredentials() {
    return _credentialStorageRepository.hasStoredCredentials();
  }

  @override
  Future<Result<String>> getStoredEmail() {
    return _credentialStorageRepository.getStoredEmail();
  }

  @override
  Future<Result<void>> saveCredentials({
    required String email,
    required String password,
  }) {
    return _credentialStorageRepository.saveCredentials(
      email: email,
      password: password,
    );
  }

  @override
  Future<Result<void>> clearCredentials() {
    return _credentialStorageRepository.clearCredentials();
  }
}
