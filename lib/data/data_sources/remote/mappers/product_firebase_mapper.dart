// data/data_sources/remote/mappers/product_firebase_mapper.dart

import 'package:firebase_database/firebase_database.dart';
import 'package:qribar_cocina/data/data_sources/remote/mappers/firebase_data_cleaner.dart';

/// 🏭 Mapper para transformar eventos de Firebase a datos de Producto.
///
/// Responsabilidad ÚNICA (SRP): Limpiar y transformar datos de productos.
final class ProductFirebaseMapper {
  const ProductFirebaseMapper({required FirebaseDataCleaner cleaner})
    : _cleaner = cleaner;

  final FirebaseDataCleaner _cleaner;

  /// Limpia y transforma un evento de Firebase a un Map de producto.
  Map<String, dynamic>? mapEvent(DatabaseEvent event) {
    final dataMap = _cleaner.extractDataMap(event);
    if (dataMap == null) return null;

    // Aplica todas las transformaciones específicas de producto
    _cleaner.cleanModifiers(dataMap);
    _cleaner.cleanAlergenos(dataMap);
    _cleaner.cleanComplementos(dataMap);
    _cleaner.injectId(dataMap, event.snapshot.key);

    return dataMap;
  }
}
