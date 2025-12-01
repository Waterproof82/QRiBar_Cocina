// data/data_sources/remote/mappers/order_firebase_mapper.dart

import 'package:qribar_cocina/data/data_sources/remote/mappers/firebase_data_cleaner.dart';

/// 🏭 Mapper para transformar eventos de Firebase a datos de Pedido.
///
/// Responsabilidad ÚNICA (SRP): Limpiar y transformar datos de pedidos.
final class OrderFirebaseMapper {
  const OrderFirebaseMapper({required FirebaseDataCleaner cleaner})
    : _cleaner = cleaner;

  final FirebaseDataCleaner _cleaner;

  /// Limpia y transforma datos crudos de un pedido.
  Map<String, dynamic>? cleanPedidoData(String id, dynamic value) {
    if (value is! Map) return null;

    final dataMap = Map<String, dynamic>.from(
      value.map((k, v) => MapEntry(k.toString(), v)),
    );

    _cleaner.injectId(dataMap, id);
    _cleaner.cleanPedidoModifiers(dataMap);

    return dataMap;
  }

  /// Extrae y limpia todos los pedidos de una mesa.
  List<Map<String, dynamic>> extractPedidosFromMesa(Map<dynamic, dynamic> raw) {
    final Map<String, dynamic> pedidosDeLaMesa = Map<String, dynamic>.from(
      raw.map((k, v) => MapEntry(k.toString(), v)),
    );

    final List<Map<String, dynamic>> cleanedOrders = [];

    pedidosDeLaMesa.forEach((pedidoId, pedidoData) {
      final cleaned = cleanPedidoData(pedidoId, pedidoData);
      if (cleaned != null) {
        cleanedOrders.add(cleaned);
      }
    });

    return cleanedOrders;
  }
}
