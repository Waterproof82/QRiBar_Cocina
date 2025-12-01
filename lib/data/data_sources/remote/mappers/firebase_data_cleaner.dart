// data/data_sources/remote/mappers/firebase_data_cleaner.dart

import 'package:firebase_database/firebase_database.dart';

/// 🧹 Limpiador de datos de Firebase.
///
/// Responsabilidad ÚNICA (SRP): Transformar datos crudos de Firebase
/// a Maps limpios con tipos correctos.
final class FirebaseDataCleaner {
  const FirebaseDataCleaner();

  /// Extrae y limpia el Map de datos de un evento de Firebase.
  Map<String, dynamic>? extractDataMap(DatabaseEvent event) {
    if (event.snapshot.value == null) return null;

    return Map<String, dynamic>.from(
      (event.snapshot.value as Map).map(
        (key, value) => MapEntry(key.toString(), value),
      ),
    );
  }

  /// Limpia los modifiers de un producto.
  void cleanModifiers(Map<String, dynamic> dataMap) {
    if (dataMap['modifiers'] is Map) {
      dataMap['modifiers'] = Map<String, dynamic>.from(
        (dataMap['modifiers'] as Map).map(
          (key, value) => MapEntry(key.toString(), value),
        ),
      );
    }
  }

  /// Limpia los alérgenos de un producto (convierte Map a List de keys).
  void cleanAlergenos(Map<String, dynamic> dataMap) {
    if (dataMap['alergenos'] is Map) {
      dataMap['alergenos'] = (dataMap['alergenos'] as Map).keys
          .map((e) => e.toString())
          .toList();
    } else if (dataMap['alergenos'] == null) {
      dataMap['alergenos'] = <String>[];
    }
  }

  /// Limpia los complementos de un producto (convierte Map a List con IDs).
  void cleanComplementos(Map<String, dynamic> dataMap) {
    if (dataMap['complementos'] is Map) {
      final Map<dynamic, dynamic> rawComplementos =
          dataMap['complementos'] as Map;

      dataMap['complementos'] = rawComplementos.entries
          .map((entry) {
            if (entry.value is! Map) return null;
            final itemMap = (entry.value as Map).map(
              (k, v) => MapEntry(k.toString(), v),
            );
            itemMap['id'] = entry.key.toString();
            return Map<String, dynamic>.from(itemMap);
          })
          .whereType<Map<String, dynamic>>()
          .toList();
    } else if (dataMap['complementos'] == null) {
      dataMap['complementos'] = <Map<String, dynamic>>[];
    }
  }

  /// Limpia los modifiers de un pedido (formato diferente al de producto).
  void cleanPedidoModifiers(Map<String, dynamic> dataMap) {
    if (dataMap['modifiers'] is List) {
      dataMap['modifiers'] = (dataMap['modifiers'] as List)
          .map((item) {
            if (item is Map) {
              return Map<String, dynamic>.from(
                item.map((k, v) => MapEntry(k.toString(), v)),
              );
            }
            return null;
          })
          .whereType<Map<String, dynamic>>()
          .toList();
    }
  }

  /// Inyecta el ID en un dataMap.
  void injectId(Map<String, dynamic> dataMap, String? id) {
    if (id != null) {
      dataMap['id'] = id;
    }
  }
}
