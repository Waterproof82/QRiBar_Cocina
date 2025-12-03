// features/app/bloc/adapters/event_stream_manager_adapter.dart

import 'dart:async';
import 'dart:developer';

import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';
import 'package:qribar_cocina/domain/repositories/event_source_repository.dart';
import 'package:qribar_cocina/features/app/bloc/ports/event_stream_manager_port.dart';

/// 🔋 ADAPTER: Concrete implementation of [EventStreamManagerPort].
///
/// Manages the subscription to the domain events stream.
/// Encapsulates connection, subscription, and resource cleanup logic.
/// Depends on [EventSourceRepository] (DIP - abstraction).
final class EventStreamManagerAdapter implements EventStreamManagerPort {
  final EventSourceRepository _eventSource;
  StreamSubscription<DomainEvent>? _subscription;

  EventStreamManagerAdapter({required EventSourceRepository eventSource})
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
