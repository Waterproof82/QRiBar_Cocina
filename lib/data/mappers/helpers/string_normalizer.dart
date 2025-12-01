// data/mappers/helpers/string_normalizer.dart

/// 🧹 Normalizador de strings para comparaciones.
///
/// Responsabilidad ÚNICA (SRP): Normalizar strings para comparaciones
/// case-insensitive y sin espacios.
final class StringNormalizer {
  const StringNormalizer();

  /// Normaliza un string eliminando espacios, caracteres especiales
  /// y convirtiendo a minúsculas.
  ///
  /// Ej: "Desayuno " → "desayuno"
  /// Ej: "Café con Leche" → "cafeconleche"
  String normalize(String input) {
    return input
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), '') // Quita cualquier tipo de espacio
        .replaceAll(RegExp(r'[^\w]'), ''); // Quita caracteres no alfanuméricos
  }
}
