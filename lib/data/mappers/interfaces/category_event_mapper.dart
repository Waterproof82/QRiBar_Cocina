// data/mappers/interfaces/category_event_mapper.dart

import 'package:qribar_cocina/domain/events/domain_events.dart';

/// 📦 Contrato para mapear categorías a eventos de dominio.
abstract interface class CategoryEventMapper {
  /// Transforma datos crudos de categorías a un DomainEvent.
  DomainEvent mapCategories(Map<String, dynamic> rawMap);
}
