import 'package:qribar_cocina/features/onboarding/domain/repositories/first_time_preferences_repository.dart';
import 'package:qribar_cocina/features/onboarding/domain/use_cases/first_time_use_case.dart';

/// Implementation of [FirstTimeUseCase].
///
/// Delegates operations to [FirstTimePreferencesRepository], keeping
/// the domain decoupled from infrastructure (DIP).
final class FirstTimeUseCaseImpl implements FirstTimeUseCase {
  final FirstTimePreferencesRepository _preferencesRepository;

  FirstTimeUseCaseImpl({
    required FirstTimePreferencesRepository preferencesRepository,
  }) : _preferencesRepository = preferencesRepository;

  @override
  Future<bool> isFirstTime() => _preferencesRepository.isFirstTime();

  @override
  Future<void> setFirstTime() =>
      _preferencesRepository.markOnboardingComplete();

  @override
  Future<void> resetFirstTime() => _preferencesRepository.resetFirstTime();
}
