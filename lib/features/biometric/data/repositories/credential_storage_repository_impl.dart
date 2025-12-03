import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/secure_credential_storage_data_source.dart';
import 'package:qribar_cocina/features/biometric/domain/repositories/credential_storage_repository.dart';

/// 💾 Repository implementation for secure credential management.
/// Implements CredentialStorageRepository (segregated from BiometricAuthRepositoryImpl).
final class CredentialStorageRepositoryImpl
    implements CredentialStorageRepository {
  final SecureCredentialStorageDataSource _secureStorageDataSource;

  CredentialStorageRepositoryImpl({
    required SecureCredentialStorageDataSource secureStorageDataSource,
  }) : _secureStorageDataSource = secureStorageDataSource;

  @override
  Future<Result<bool>> hasStoredCredentials() async {
    try {
      return Result.success(await _secureStorageDataSource.hasCredentials());
    } catch (e) {
      return const Result.failure(error: RepositoryError.noStoredCredentials());
    }
  }

  @override
  Future<Result<String>> getStoredEmail() async {
    try {
      final hasCreds = await _secureStorageDataSource.hasCredentials();
      if (!hasCreds) {
        return const Result.failure(
          error: RepositoryError.noStoredCredentials(),
        );
      }

      final email = await _secureStorageDataSource.getEmail();
      if (email == null || email.isEmpty) {
        return const Result.failure(error: RepositoryError.infoNotMatching());
      }

      return Result.success(email);
    } catch (e) {
      return Result.failure(
        error: RepositoryError.fromDataSourceError(
          NetworkError.fromException(e),
        ),
      );
    }
  }

  @override
  Future<Result<String>> getStoredPassword() async {
    try {
      final hasCreds = await _secureStorageDataSource.hasCredentials();
      if (!hasCreds) {
        return const Result.failure(
          error: RepositoryError.noStoredCredentials(),
        );
      }

      final password = await _secureStorageDataSource.getPassword();
      if (password == null || password.isEmpty) {
        return const Result.failure(error: RepositoryError.infoNotMatching());
      }

      return Result.success(password);
    } catch (e) {
      return Result.failure(
        error: RepositoryError.fromDataSourceError(
          NetworkError.fromException(e),
        ),
      );
    }
  }

  @override
  Future<Result<void>> saveCredentials({
    required String email,
    required String password,
  }) async {
    try {
      await _secureStorageDataSource.saveCredentials(
        email: email,
        password: password,
      );
      return const Result.success(null);
    } catch (e) {
      return const Result.failure(error: RepositoryError.securityError());
    }
  }

  @override
  Future<Result<void>> clearCredentials() async {
    try {
      await _secureStorageDataSource.clearCredentials();
      return const Result.success(null);
    } catch (e) {
      return const Result.failure(error: RepositoryError.securityError());
    }
  }
}
