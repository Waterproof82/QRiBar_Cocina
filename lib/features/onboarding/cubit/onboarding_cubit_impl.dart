import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_state.dart';
import 'package:qribar_cocina/features/onboarding/domain/use_cases/first_time_use_case.dart';

/// Concrete implementation of [OnboardingCubit].
///
/// Handles onboarding state and ensures consistency between memory and local storage.
/// - Uses in-memory cache to avoid repeated reads.
/// - Only allows executing `setFirstTime()` once and updates cache immediately.
final class OnboardingCubitImpl extends OnboardingCubit {
  OnboardingCubitImpl({required FirstTimeUseCase firstTimeUseCase})
    : _firstTimeUseCase = firstTimeUseCase,
      super(const OnboardingState.initial());

  final FirstTimeUseCase _firstTimeUseCase;
  bool? _cachedFirstTime;

  @override
  Future<void> setFirstTime() async {
    try {
      if (_cachedFirstTime == null || _cachedFirstTime == true) {
        await _firstTimeUseCase.setFirstTime();
        _cachedFirstTime = false;
      }
    } catch (e) {
      emit(
        OnboardingState.error(
          error: RepositoryError.fromDataSourceError(
            NetworkError.fromException(e),
          ),
        ),
      );
    }
  }

  @override
  Future<bool> isFirstTime() async {
    if (_cachedFirstTime != null) return _cachedFirstTime!;
    try {
      final value = await _firstTimeUseCase.isFirstTime();
      _cachedFirstTime = value;
      return value;
    } catch (e) {
      emit(
        OnboardingState.error(
          error: RepositoryError.fromDataSourceError(
            NetworkError.fromException(e),
          ),
        ),
      );
      return true;
    }
  }

  @override
  Future<void> resetOnLogout() async {
    try {
      await _firstTimeUseCase.resetFirstTime();
      _cachedFirstTime = true;
    } catch (e) {
      _cachedFirstTime = true;
    }
  }
}
