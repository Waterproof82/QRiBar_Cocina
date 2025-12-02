// domain/ports/event_source_port.dart (PUERTO DE LECTURA)

import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart'; // Domain Events puros

/// Puerto de abstracción para la fuente de eventos en tiempo real (EDA).
///
/// Permite que la capa de Aplicación/BLoC reciba Domain Events
/// sin conocer la implementación del Repositorio (DIP).
abstract interface class EventSourcePort {
  /// Devuelve un Stream de Domain Events puros.
  Stream<DomainEvent> get domainEventsStream;

  /// Inicializa la conexión (Responsabilidad delegada a la infraestructura).
  Future<Result<void>> initializeListeners();

  /// Para liberar recursos.
  Future<void> dispose();
}
