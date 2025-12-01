// data/mappers/helpers/safe_parser.dart

/// 🛡️ Parser seguro para datos de Firebase.
///
/// Responsabilidad ÚNICA (SRP): Parsear iterables de Maps de forma segura,
/// ignorando elementos inválidos sin lanzar excepciones.
final class SafeParser {
  const SafeParser();

  /// Parsea una colección de datos crudos a DTOs de forma segura.
  ///
  /// - [rawValues]: Iterable de datos crudos (pueden ser Maps u otros)
  /// - [fromJson]: Función factory del DTO
  /// - [customCleaner]: Limpiador opcional para pre-procesar datos
  ///
  /// Retorna solo los elementos que se parsearon correctamente.
  Iterable<D> parse<D>({
    required Iterable rawValues,
    required D Function(Map<String, dynamic> json) fromJson,
    Map<String, dynamic> Function(Map<String, dynamic> raw)? customCleaner,
  }) {
    return rawValues.where((e) => e is Map).map((e) {
      try {
        var data = Map<String, dynamic>.from(
          (e as Map).map((k, v) => MapEntry(k.toString(), v)),
        );
        if (customCleaner != null) {
          data = customCleaner(data);
        }
        return fromJson(data);
      } catch (_) {
        return null;
      }
    }).whereType<D>();
  }
}
