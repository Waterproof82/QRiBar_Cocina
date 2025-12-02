/// Port para gestionar las preferencias de primera vez.
///
/// Define el contrato que la capa de dominio necesita para
/// verificar y gestionar si es la primera vez que el usuario
/// usa la aplicación.
abstract interface class FirstTimePreferencesPort {
  /// Verifica si es la primera vez que el usuario usa la app.
  ///
  /// Retorna `true` si es la primera vez, `false` en caso contrario.
  Future<bool> isFirstTime();

  /// Marca que el usuario ya completó el onboarding.
  Future<void> markOnboardingComplete();

  /// Resetea el estado de primera vez (útil para testing).
  Future<void> resetFirstTime();
}
