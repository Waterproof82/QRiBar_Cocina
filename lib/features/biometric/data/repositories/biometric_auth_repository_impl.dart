import 'package:local_auth_android/local_auth_android.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/biometric_auth_data_source.dart';
import 'package:qribar_cocina/features/biometric/domain/repositories/biometric_auth_repository.dart';
import 'package:qribar_cocina/features/biometric/domain/repositories/credential_storage_repository.dart';
import 'package:qribar_cocina/features/biometric/domain/value_objects/value_objects.dart';
import 'package:qribar_cocina/features/login/domain/repositories/login_repository.dart';

/// 🔐 Repository implementation for biometric authentication.
/// Only handles authentication, delegates storage to CredentialStorageRepository (ISP).
final class BiometricAuthRepositoryImpl implements BiometricAuthRepository {
  final BiometricAuthDataSource _biometricDataSource;
  final CredentialStorageRepository _credentialStorage;
  final LoginRepository _loginRepository;

  BiometricAuthRepositoryImpl({
    required BiometricAuthDataSource biometricDataSource,
    required CredentialStorageRepository credentialStorage,
    required LoginRepository loginRepository,
  }) : _biometricDataSource = biometricDataSource,
       _credentialStorage = credentialStorage,
       _loginRepository = loginRepository;

  @override
  Future<Result<bool>> canAuthenticateWithBiometrics() {
    return _biometricDataSource.canAuthenticate();
  }

  @override
  Future<Result<void>> authenticateAndLogin({
    required String localizedReason,
    required BiometricAuthMessages messages,
  }) async {
    try {
      // Verify credentials using the segregated repository
      final hasCredsResult = await _credentialStorage.hasStoredCredentials();

      return await hasCredsResult.when(
        success: (hasCreds) async {
          if (!hasCreds) {
            return const Result.failure(
              error: RepositoryError.noStoredCredentials(),
            );
          }

          // Convert Value Object → AndroidAuthMessages
          final androidMessages = _toAndroidAuthMessages(messages);

          final authResult = await _biometricDataSource.authenticate(
            localizedReason: localizedReason,
            androidAuthMessages: androidMessages,
          );

          return await authResult.when(
            success: (isAuthenticated) async {
              if (!isAuthenticated) {
                return const Result.failure(
                  error: RepositoryError.biometricAuthFailed(),
                );
              }

              // Get credentials from the segregated repository
              final emailResult = await _credentialStorage.getStoredEmail();

              return await emailResult.when(
                success: (email) async {
                  final passwordResult = await _credentialStorage
                      .getStoredPassword();

                  return await passwordResult.when(
                    success: (password) async {
                      return _loginRepository.loginWithEmailAndPassword(
                        email: email,
                        password: password,
                      );
                    },
                    failure: (error) => Result.failure(error: error),
                  );
                },
                failure: (error) => Result.failure(error: error),
              );
            },
            failure: (error) => Result.failure(error: error),
          );
        },
        failure: (error) => Result.failure(error: error),
      );
    } catch (e) {
      return Result.failure(
        error: RepositoryError.fromDataSourceError(
          NetworkError.fromException(e),
        ),
      );
    }
  }

  /// 🔄 Converts BiometricAuthMessages (domain) → AndroidAuthMessages (infra)
  AndroidAuthMessages _toAndroidAuthMessages(BiometricAuthMessages messages) {
    return AndroidAuthMessages(
      signInTitle: messages.signInTitle,
      cancelButton: messages.cancelButton,
      biometricHint: messages.biometricHint,
      biometricNotRecognized: messages.biometricNotRecognized,
      biometricRequiredTitle: messages.biometricRequiredTitle,
      biometricSuccess: messages.biometricSuccess,
      deviceCredentialsRequiredTitle: messages.deviceCredentialsRequiredTitle,
      deviceCredentialsSetupDescription:
          messages.deviceCredentialsSetupDescription,
      goToSettingsButton: messages.goToSettingsButton,
      goToSettingsDescription: messages.goToSettingsDescription,
    );
  }
}
