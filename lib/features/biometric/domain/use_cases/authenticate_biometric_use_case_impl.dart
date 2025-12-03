import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/biometric/domain/repositories/biometric_auth_repository.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/authenticate_biometric_use_case.dart';
import 'package:qribar_cocina/features/biometric/domain/value_objects/value_objects.dart';

/// Implementation of [AuthenticateBiometricUseCase].
/// Segregated - only uses BiometricAuthRepository (SRP).
final class AuthenticateBiometricUseCaseImpl
    implements AuthenticateBiometricUseCase {
  final BiometricAuthRepository _biometricAuthRepository;

  AuthenticateBiometricUseCaseImpl({
    required BiometricAuthRepository biometricAuthRepository,
  }) : _biometricAuthRepository = biometricAuthRepository;

  @override
  Future<Result<bool>> callCanAuthenticate() {
    return _biometricAuthRepository.canAuthenticateWithBiometrics();
  }

  @override
  Future<Result<void>> callAuthenticateAndLogin({
    required String localizedReason,
    required BiometricAuthMessages messages,
  }) {
    return _biometricAuthRepository.authenticateAndLogin(
      localizedReason: localizedReason,
      messages: messages,
    );
  }
}
