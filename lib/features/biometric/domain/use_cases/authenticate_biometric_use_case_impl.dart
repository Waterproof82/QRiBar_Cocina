import 'package:local_auth_android/local_auth_android.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/biometric_auth_port.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/authenticate_biometric_use_case.dart';

/// Concrete implementation of [AuthenticateBiometricUseCase].
final class AuthenticateWithBiometricsUseCaseImpl
    implements AuthenticateBiometricUseCase {
  final BiometricAuthPort _repository;

  AuthenticateWithBiometricsUseCaseImpl({required BiometricAuthPort repository})
    : _repository = repository;

  @override
  Future<Result<bool>> callCanAuthenticate() {
    return _repository.canAuthenticateWithBiometrics();
  }

  @override
  Future<Result<void>> callAuthenticateAndLogin({
    required String localizedReason,
    required AndroidAuthMessages androidAuthMessages,
  }) {
    return _repository.authenticateAndLogin(
      localizedReason: localizedReason,
      androidAuthMessages: androidAuthMessages,
    );
  }

  @override
  Future<Result<bool>> hasStoredCredentials() {
    return _repository.hasStoredCredentials();
  }

  @override
  Future<Result<String>> getStoredEmail() {
    return _repository.getStoredEmail();
  }
}
