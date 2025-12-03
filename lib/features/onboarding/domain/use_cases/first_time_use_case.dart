/// Contract for managing first-time user experience.
abstract interface class FirstTimeUseCase {
  /// Checks if it's the first time the user uses the app.
  Future<bool> isFirstTime();

  /// Marks that the user has completed onboarding.
  Future<void> setFirstTime();

  /// Resets the first-time state (useful for testing).
  Future<void> resetFirstTime();
}
