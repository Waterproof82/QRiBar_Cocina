import 'package:qribar_cocina/app/types/result.dart';

/// Use Case para gestión de credenciales biométricas.
/// Responsabilidad única: operaciones CRUD sobre credenciales almacenadas.
abstract interface class CredentialsUseCase {
  /// Verifica si hay credenciales almacenadas.
  Future<Result<bool>> hasStoredCredentials();

  /// Obtiene el email almacenado.
  Future<Result<String>> getStoredEmail();

  /// Guarda credenciales de forma segura.
  Future<Result<void>> saveCredentials({
    required String email,
    required String password,
  });

  /// Elimina credenciales almacenadas.
  Future<Result<void>> clearCredentials();
}
