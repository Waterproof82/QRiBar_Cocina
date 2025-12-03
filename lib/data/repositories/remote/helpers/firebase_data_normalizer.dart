// data/repositories/remote/helpers/firebase_data_normalizer.dart

/// 🔧 Firebase data normalizer.
///
/// Single Responsibility (SRP): Convert Firebase structures
/// (nested Lists/Maps) to normalized Map<ID, Data>.
///
/// Firebase may return data in different formats:
/// - As List: [{ id: '1', ... }, { id: '2', ... }]
/// - As Map: { '1': { id: '1', ... }, '2': { id: '2', ... } }
///
/// This class normalizes both to: { 'id1': {...}, 'id2': {...} }
final class FirebaseDataNormalizer {
  const FirebaseDataNormalizer();

  /// Normalizes Firebase Maps/Lists to Map<ID, Data>
  ///
  /// [rawData] - Raw data from Firebase (List or Map)
  /// Returns: Normalized Map<String, dynamic> with ID as key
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
        // Use item's ID, or Map key if not exists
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
