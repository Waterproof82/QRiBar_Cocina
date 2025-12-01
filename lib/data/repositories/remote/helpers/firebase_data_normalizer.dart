// data/repositories/remote/helpers/firebase_data_normalizer.dart

/// 🔧 Normalizador de datos de Firebase.
///
/// Responsabilidad ÚNICA (SRP): Convertir estructuras de Firebase
/// (Lists/Maps anidados) a Map<ID, Data> normalizado.
///
/// Firebase puede devolver datos en diferentes formatos:
/// - Como List: [{ id: '1', ... }, { id: '2', ... }]
/// - Como Map: { '1': { id: '1', ... }, '2': { id: '2', ... } }
///
/// Esta clase normaliza ambos a: { 'id1': {...}, 'id2': {...} }
final class FirebaseDataNormalizer {
  const FirebaseDataNormalizer();

  /// Normaliza Mapas/Listas de Firebase a Map<ID, Data>
  ///
  /// [rawData] - Datos crudos de Firebase (List o Map)
  /// Returns: Map<String, dynamic> normalizado con ID como clave
  Map<String, dynamic> normalize(dynamic rawData) {
    if (rawData == null) return {};

    final Map<String, dynamic> result = {};

    if (rawData is List) {
      _normalizeList(rawData, result);
    } else if (rawData is Map) {
      _normalizeMap(rawData, result);
    }

    return result;
  }

  void _normalizeList(List rawList, Map<String, dynamic> result) {
    for (final item in rawList) {
      if (item is Map) {
        final mapItem = _toStringKeyMap(item);
        final id = mapItem['id']?.toString();
        if (id != null) {
          result[id] = mapItem;
        }
      }
    }
  }

  void _normalizeMap(Map rawMap, Map<String, dynamic> result) {
    for (final entry in rawMap.entries) {
      if (entry.value is Map) {
        final mapItem = _toStringKeyMap(entry.value as Map);
        // Usa el ID del item, o la key del Map si no existe
        final id = mapItem['id']?.toString() ?? entry.key.toString();
        result[id] = mapItem;
      }
    }
  }

  Map<String, dynamic> _toStringKeyMap(Map original) {
    return Map<String, dynamic>.from(
      original.map((k, v) => MapEntry(k.toString(), v)),
    );
  }
}
