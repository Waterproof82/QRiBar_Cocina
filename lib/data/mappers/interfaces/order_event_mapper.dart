// data/mappers/interfaces/order_event_mapper.dart

import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';

/// 📦 Contrato para mapear pedidos a eventos de dominio.
abstract interface class OrderEventMapper {
  /// Transforma datos crudos de pedidos a un DomainEvent.
  ///
  /// Requiere cachés de productos y categorías para enriquecer los datos.
  DomainEvent mapOrders(
    Map<String, dynamic> rawMap, {
    required Map<String, Product> productCache,
    required Map<String, CategoriaProducto> categoryCache,
  });
}
