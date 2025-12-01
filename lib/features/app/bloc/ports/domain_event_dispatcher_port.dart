// features/app/bloc/services/domain_event_dispatcher_port.dart

import 'package:qribar_cocina/domain/events/domain_events.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';

/// 🛡️ ISP: Puerto/Interfaz para el despachador de eventos de dominio.
///
/// Permite mockear [DomainEventDispatcher] en tests (DIP).
abstract interface class DomainEventDispatcherPort {
  /// Despacha el [DomainEvent] al handler correspondiente.
  ///
  /// Retorna el nuevo [DataListenerState] o `null` si el estado no es válido.
  DataListenerState? dispatch(DomainEvent event, ListenerState currentState);
}
