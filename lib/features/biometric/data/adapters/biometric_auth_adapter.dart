import 'package:local_auth_android/local_auth_android.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/biometric_auth_data_source.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/biometric_auth_port.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/credential_storage_port.dart';
import 'package:qribar_cocina/features/biometric/domain/value_objects/value_objects.dart';
import 'package:qribar_cocina/features/login/domain/use_cases/login_use_case.dart';

/// 🔐 Adapter para autenticación biométrica.
/// Solo maneja autenticación, delega storage a CredentialStoragePort (ISP).
final class BiometricAuthAdapter implements BiometricAuthPort {
  final BiometricAuthDataSource _biometricDataSource;
  final CredentialStoragePort _credentialStorage;
  final LoginUseCase _loginUseCase;

  BiometricAuthAdapter({
    required BiometricAuthDataSource biometricDataSource,
    required CredentialStoragePort credentialStorage,
    required LoginUseCase loginUseCase,
  }) : _biometricDataSource = biometricDataSource,
       _credentialStorage = credentialStorage,
       _loginUseCase = loginUseCase;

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
      // Verifica credenciales usando el port segregado
      final hasCredsResult = await _credentialStorage.hasStoredCredentials();

      return await hasCredsResult.when(
        success: (hasCreds) async {
          if (!hasCreds) {
            return const Result.failure(
              error: RepositoryError.noStoredCredentials(),
            );
          }

          // Convierte Value Object → AndroidAuthMessages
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

              // Obtiene credenciales del port segregado
              final emailResult = await _credentialStorage.getStoredEmail();

              return await emailResult.when(
                success: (email) async {
                  final passwordResult = await _credentialStorage
                      .getStoredPassword();

                  return await passwordResult.when(
                    success: (password) async {
                      return _loginUseCase(email: email, password: password);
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

  /// 🔄 Convierte BiometricAuthMessages (dominio) → AndroidAuthMessages (infra)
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
