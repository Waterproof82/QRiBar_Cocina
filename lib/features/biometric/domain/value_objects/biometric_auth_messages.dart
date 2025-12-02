/// Value Object para mensajes de autenticación biométrica.
/// El dominio NO conoce AndroidAuthMessages ni IOSAuthMessages.
/// Los valores deben venir de AppLocalizations (l10n).
final class BiometricAuthMessages {
  final String signInTitle;
  final String cancelButton;
  final String biometricHint;
  final String biometricNotRecognized;
  final String biometricRequiredTitle;
  final String biometricSuccess;
  final String deviceCredentialsRequiredTitle;
  final String deviceCredentialsSetupDescription;
  final String goToSettingsButton;
  final String goToSettingsDescription;

  const BiometricAuthMessages({
    required this.signInTitle,
    required this.cancelButton,
    required this.biometricHint,
    required this.biometricNotRecognized,
    required this.biometricRequiredTitle,
    required this.biometricSuccess,
    required this.deviceCredentialsRequiredTitle,
    required this.deviceCredentialsSetupDescription,
    required this.goToSettingsButton,
    required this.goToSettingsDescription,
  });
}
