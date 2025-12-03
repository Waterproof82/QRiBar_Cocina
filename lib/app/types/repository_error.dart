// app/types/repository_error.dart
//
// ✅ REFACTORIZADO: Solo definición de tipos (SRP)
// La lógica de conversión está en converters/

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/app/types/errors/converters/firebase_error_converter.dart';
import 'package:qribar_cocina/app/types/errors/converters/network_to_repo_converter.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';

part 'repository_error.freezed.dart';

/// 🚨 Errores de repositorio del dominio.
///
/// Responsabilidad ÚNICA (SRP): Definir los tipos de errores de repositorio.
/// La conversión desde NetworkError se delega a [NetworkToRepoConverter].
/// La conversión desde Firebase se delega a [FirebaseErrorConverter].
@freezed
sealed class RepositoryError with _$RepositoryError {
  const factory RepositoryError.badRequestListErrors(List<String> listErrors) =
      BadRequestListErrors;
  const factory RepositoryError.securityError() = SecurityError;
  const factory RepositoryError.badRequest() = BadRequest;
  const factory RepositoryError.noAccess() = NoAccess;
  const factory RepositoryError.notFoundResource() = NotFoundResource;
  const factory RepositoryError.serverError() = ServerError;
  const factory RepositoryError.noInternetConnection() = NoInternetConnection;
  const factory RepositoryError.authExpired() = AuthExpired;
  const factory RepositoryError.infoNotMatching() = InfoNotMatching;
  const factory RepositoryError.listErrors(List<String> errorList) =
      ListErrorsM;
  const factory RepositoryError.userNotFound() = UserNotFound;
  const factory RepositoryError.wrongPassword() = WrongPassword;

  // Biometrics
  const factory RepositoryError.noStoredCredentials() = _NoStoredCredentials;
  const factory RepositoryError.biometricAuthFailed() = _BiometricAuthFailed;
  const factory RepositoryError.biometricHardwareUnavailable() =
      _BiometricHardwareUnavailable;
  const factory RepositoryError.biometricAuthCancelled() =
      _BiometricAuthCancelled;

  /// Convierte un [NetworkError] a [RepositoryError].
  ///
  /// Delega a [NetworkToRepoConverter] para mantener SRP.
  /// @deprecated Usar [NetworkToRepoConverter.convert] directamente para DIP.
  static RepositoryError fromDataSourceError(NetworkError error) {
    const converter = NetworkToRepoConverter();
    return converter.convert(error);
  }

  /// Convierte un código de error de Firebase Auth a [RepositoryError].
  ///
  /// Delega a [FirebaseErrorConverter] para mantener SRP.
  /// @deprecated Usar [FirebaseErrorConverter.convert] directamente para DIP.
  static RepositoryError fromFirebaseAuthError(String errorCode) {
    const converter = FirebaseErrorConverter();
    return converter.convert(errorCode);
  }
}
