import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/biometric_auth_port.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/save_biometric_credentials_use_case.dart';

/// Concrete implementation of [SaveBiometricCredentialsUseCase].
final class SaveBiometricCredentialsUseCaseImpl
    implements SaveBiometricCredentialsUseCase {
  final BiometricAuthPort _repository;

  SaveBiometricCredentialsUseCaseImpl({required BiometricAuthPort repository})
    : _repository = repository;

  @override
  Future<Result<void>> call({required String email, required String password}) {
    return _repository.saveBiometricCredentials(
      email: email,
      password: password,
    );
  }
}
