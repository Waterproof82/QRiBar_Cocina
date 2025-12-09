// app/types/errors/converters/network_to_repo_converter.dart
//
// 🔄 Convertidor de NetworkError a RepositoryError
// SRP: Única responsabilidad - mapear errores de red a errores de repositorio

import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';

/// 🔄 Convierte [NetworkError] a [RepositoryError].
///
/// Responsabilidad ÚNICA (SRP): Mapear errores de la capa de datos
/// a errores de la capa de dominio/repositorio.
final class NetworkToRepoConverter {
  const NetworkToRepoConverter();

  /// Convierte un [NetworkError] al [RepositoryError] correspondiente.
  RepositoryError convert(NetworkError error) {
    return error.maybeWhen(
      badRequestListErrors: (errors) =>
          RepositoryError.badRequestListErrors(errors),
      infoNotMatching: RepositoryError.infoNotMatching,
      badRequest: () => const RepositoryError.badRequest(),
      forbidden: () => const RepositoryError.noAccess(),
      notFound: (_) => const RepositoryError.notFoundResource(),
      internalServerError: () => const RepositoryError.serverError(),
      noInternetConnection: () => const RepositoryError.noInternetConnection(),
      unauthorizedRequest: () => const RepositoryError.authExpired(),
      noStoredCredentials: () => const RepositoryError.noStoredCredentials(),
      biometricAuthFailed: () => const RepositoryError.biometricAuthFailed(),
      biometricHardwareUnavailable: () =>
          const RepositoryError.biometricHardwareUnavailable(),
      biometricAuthCancelled: () =>
          const RepositoryError.biometricAuthCancelled(),
      orElse: () => const RepositoryError.serverError(),
    );
  }
}
