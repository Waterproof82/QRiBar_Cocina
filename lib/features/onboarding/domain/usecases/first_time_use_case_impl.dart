import 'package:qribar_cocina/features/onboarding/domain/ports/first_time_preferences_port.dart';
import 'package:qribar_cocina/features/onboarding/domain/usecases/first_time_usecase.dart';

/// Implementación de [FirstTimeUseCase].
///
/// Delega las operaciones al [FirstTimePreferencesPort], manteniendo
/// el dominio desacoplado de la infraestructura (DIP).
final class FirstTimeUseCaseImpl implements FirstTimeUseCase {
  final FirstTimePreferencesPort _preferencesPort;

  FirstTimeUseCaseImpl({required FirstTimePreferencesPort preferencesPort})
    : _preferencesPort = preferencesPort;

  @override
  Future<bool> isFirstTime() => _preferencesPort.isFirstTime();

  @override
  Future<void> setFirstTime() => _preferencesPort.markOnboardingComplete();

  @override
  Future<void> resetFirstTime() => _preferencesPort.resetFirstTime();
}
