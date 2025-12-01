// features/app/bloc/services/event_stream_manager_port.dart

import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';

/// 🛡️ Callback para notificar eventos de dominio recibidos.
typedef OnDomainEvent = void Function(DomainEvent event);

/// 🛡️ Callback para notificar errores del stream.
typedef OnStreamError = void Function(RepositoryError error);

/// 🛡️ ISP: Puerto/Interfaz para la gestión del stream de eventos.
///
/// Permite mockear [EventStreamManager] en tests (DIP).
abstract interface class EventStreamManagerPort {
  /// Indica si hay una suscripción activa.
  bool get isListening;

  /// Inicializa los listeners y comienza a escuchar eventos.
  Future<Result<void>> startListening({
    required OnDomainEvent onEvent,
    required OnStreamError onError,
  });

  /// Detiene la escucha y libera los recursos.
  Future<void> stopListening();

  /// Libera todos los recursos.
  Future<void> dispose();
}
