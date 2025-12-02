import 'package:qribar_cocina/app/types/result.dart';

/// 💾 Port para gestión de credenciales seguras.
/// Segregado de BiometricAuthPort (ISP - Interface Segregation Principle).
abstract interface class CredentialStoragePort {
  /// Verifica si hay credenciales almacenadas.
  Future<Result<bool>> hasStoredCredentials();

  /// Obtiene el email almacenado.
  Future<Result<String>> getStoredEmail();

  /// Obtiene el password almacenado.
  Future<Result<String>> getStoredPassword();

  /// Guarda credenciales de forma segura.
  Future<Result<void>> saveCredentials({
    required String email,
    required String password,
  });

  /// Elimina credenciales almacenadas.
  Future<Result<void>> clearCredentials();
}
