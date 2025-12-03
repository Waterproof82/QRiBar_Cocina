// app/types/errors/converters/firebase_error_converter.dart
//
// 🔄 Convertidor de códigos de error de Firebase Auth a RepositoryError
// SRP: Única responsabilidad - mapear errores de Firebase

import 'dart:developer';

import 'package:qribar_cocina/app/types/repository_error.dart';

/// 🔄 Convierte códigos de error de Firebase Auth a [RepositoryError].
///
/// Responsabilidad ÚNICA (SRP): Mapear códigos de error de Firebase
/// a errores de repositorio del dominio.
final class FirebaseErrorConverter {
  const FirebaseErrorConverter();

  /// Mapa de códigos de Firebase Auth a RepositoryError.
  static const Map<String, RepositoryError> _errorMap = {
    'user-not-found': RepositoryError.userNotFound(),
    'wrong-password': RepositoryError.wrongPassword(),
    'invalid-email': RepositoryError.userNotFound(),
    'user-disabled': RepositoryError.noAccess(),
    'too-many-requests': RepositoryError.securityError(),
    'email-already-in-use': RepositoryError.badRequest(),
    'operation-not-allowed': RepositoryError.serverError(),
    'network-request-failed': RepositoryError.noInternetConnection(),
    'invalid-credential': RepositoryError.authExpired(),
  };

  /// Convierte un código de error de Firebase al [RepositoryError] correspondiente.
  RepositoryError convert(String errorCode) {
    final error = _errorMap[errorCode];
    if (error == null) {
      log('[FirebaseAuth] Código desconocido: $errorCode');
    }
    return error ?? const RepositoryError.badRequest();
  }
}
