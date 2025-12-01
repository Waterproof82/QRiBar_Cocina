import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/biometric_auth_port.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/clear_biometric_credentials_use_case.dart';

/// Concrete implementation of [ClearBiometricCredentialsUseCase].
final class ClearBiometricCredentialsUseCaseImpl
    implements ClearBiometricCredentialsUseCase {
  final BiometricAuthPort _repository;

  ClearBiometricCredentialsUseCaseImpl({required BiometricAuthPort repository})
    : _repository = repository;

  @override
  Future<Result<void>> call() {
    return _repository.clearBiometricCredentials();
  }
}
