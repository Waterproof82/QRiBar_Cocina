// data/mappers/interfaces/product_event_mapper.dart

import 'package:qribar_cocina/domain/events/domain_events.dart';

/// 📦 Contrato para mapear productos a eventos de dominio.
abstract interface class ProductEventMapper {
  /// Transforma datos crudos de productos a un DomainEvent.
  DomainEvent mapProducts(Map<String, dynamic> rawMap);
}
