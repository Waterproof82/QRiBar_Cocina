// data/data_sources/remote/mappers/category_firebase_mapper.dart

import 'package:firebase_database/firebase_database.dart';
import 'package:qribar_cocina/data/data_sources/remote/mappers/firebase_data_cleaner.dart';

/// 🏭 Mapper para transformar eventos de Firebase a datos de Categoría.
///
/// Responsabilidad ÚNICA (SRP): Limpiar y transformar datos de categorías.
final class CategoryFirebaseMapper {
  const CategoryFirebaseMapper({required FirebaseDataCleaner cleaner})
    : _cleaner = cleaner;

  final FirebaseDataCleaner _cleaner;

  /// Limpia y transforma un evento de Firebase a un Map de categoría.
  Map<String, dynamic>? mapEvent(DatabaseEvent event) {
    final dataMap = _cleaner.extractDataMap(event);
    if (dataMap == null) return null;

    _cleaner.injectId(dataMap, event.snapshot.key);

    return dataMap;
  }
}
