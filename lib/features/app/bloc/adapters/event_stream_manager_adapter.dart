// features/app/bloc/adapters/event_stream_manager_adapter.dart

import 'dart:async';
import 'dart:developer';

import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';
import 'package:qribar_cocina/domain/ports/event_source_port.dart';
import 'package:qribar_cocina/features/app/bloc/ports/event_stream_manager_port.dart';

/// 🔋 ADAPTER: Implementación concreta de [EventStreamManagerPort].
///
/// Gestiona la suscripción al stream de eventos de dominio.
/// Encapsula la lógica de conexión, suscripción y limpieza de recursos.
/// Depende de [EventSourcePort] (DIP - abstracción).
final class EventStreamManagerAdapter implements EventStreamManagerPort {
  final EventSourcePort _eventSource;
  StreamSubscription<DomainEvent>? _subscription;

  EventStreamManagerAdapter({required EventSourcePort eventSource})
    : _eventSource = eventSource;

  @override
  bool get isListening => _subscription != null;

  @override
  Future<Result<void>> startListening({
    required OnDomainEvent onEvent,
    required OnStreamError onError,
  }) async {
    final result = await _eventSource.initializeListeners();

    result.when(
      success: (_) {
        _subscription?.cancel();
        _subscription = _eventSource.domainEventsStream.listen(
          onEvent,
          onError: (Object error) {
            final repoError = RepositoryError.fromDataSourceError(
              NetworkError.fromException(error),
            );
            onError(repoError);
          },
        );
      },
      failure: (_) {
        // El error se propaga a través del Result
      },
    );

    return result;
  }

  @override
  Future<void> stopListening() async {
    log('🛑 [EventStreamManager] Deteniendo listeners...');
    await _subscription?.cancel();
    _subscription = null;
    await _eventSource.dispose();
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    await _eventSource.dispose();
  }
}
