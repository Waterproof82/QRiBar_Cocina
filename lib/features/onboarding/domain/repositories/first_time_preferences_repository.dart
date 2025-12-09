/// Contract for managing first-time user preferences.
///
/// Defines the contract that the domain layer needs to verify
/// and manage whether it's the first time the user uses the application.
abstract interface class FirstTimePreferencesRepository {
  /// Checks if it's the first time the user uses the app.
  ///
  /// Returns `true` if it's the first time, `false` otherwise.
  Future<bool> isFirstTime();

  /// Marks that the user has completed onboarding.
  Future<void> markOnboardingComplete();

  /// Resets the first-time state (useful for testing).
  Future<void> resetFirstTime();
}
