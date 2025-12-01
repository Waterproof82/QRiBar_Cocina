// features/app/bloc/listener_bloc_impl.dart
//
// 🛡️ PRINCIPIOS APLICADOS:
// - SRP: Cada handler tiene una única responsabilidad
// - DIP: Depende de abstracciones (UseCases, EventStreamManagerPort, DomainEventDispatcherPort)
// - ISP: Interfaces segregadas (DomainDataHandler<T>, Ports)
// - Clean Architecture: Separación clara de capas y dependencias hacia adentro

import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';
// Use Cases (DIP - depende de abstracciones)
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case.dart';
// Bloc Contract
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart';
import 'package:qribar_cocina/features/app/bloc/listener_event.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';
// Ports (DIP - interfaces para los servicios)
import 'package:qribar_cocina/features/app/bloc/services/domain_event_dispatcher_port.dart';
import 'package:qribar_cocina/features/app/bloc/services/event_stream_manager_port.dart';

/// 🛡️ Implementación del ListenerBloc siguiendo SOLID y Clean Architecture.
///
/// **Responsabilidades (SRP):**
/// - Orquestar el flujo de eventos entre la UI y el dominio.
/// - Delegar el procesamiento de datos a los handlers especializados.
/// - Delegar la gestión de streams al [EventStreamManagerPort].
/// - Delegar el dispatch de eventos al [DomainEventDispatcherPort].
///
/// **Dependencias (DIP):**
/// - Depende de abstracciones (UseCases, Ports) no de implementaciones concretas.
/// - Los handlers son inyectados a través del [DomainEventDispatcherPort].
final class ListenerBlocImpl extends ListenerBloc {
  // Puertos (DIP: depende de abstracciones)
  final EventStreamManagerPort _streamManager;
  final DomainEventDispatcherPort _eventDispatcher;

  // Use Cases (DIP: abstracciones de dominio)
  final UpdatePedidoEstadoUseCase _updateEstadoUseCase;
  final UpdateEnMarchaPedidoUseCase _updateEnMarchaUseCase;

  ListenerBlocImpl({
    required EventStreamManagerPort streamManager,
    required DomainEventDispatcherPort eventDispatcher,
    required UpdatePedidoEstadoUseCase updateEstadoUseCase,
    required UpdateEnMarchaPedidoUseCase updateEnMarchaUseCase,
  }) : _streamManager = streamManager,
       _eventDispatcher = eventDispatcher,
       _updateEstadoUseCase = updateEstadoUseCase,
       _updateEnMarchaUseCase = updateEnMarchaUseCase,
       super(const ListenerState.initial()) {
    on<ListenerEvent>(_onEvent);
  }

  // ===========================================================================
  // EVENT HANDLER PRINCIPAL
  // ===========================================================================

  Future<void> _onEvent(
    ListenerEvent event,
    Emitter<ListenerState> emit,
  ) async {
    await event.map(
      startListening: (_) => _handleStartListening(emit),
      domainEventReceived: (e) async =>
          _handleDomainEventReceived(e.domainEvent, emit),
      updateEstadoPedido: (e) => _handleUpdateEstadoPedido(e, emit),
      updateEnMarchaPedido: (e) => _handleUpdateEnMarchaPedido(e, emit),
      streamError: (e) async => _handleStreamError(e.error, emit),
      stopListening: (_) => _handleStopListening(emit),
    );
  }

  // ===========================================================================
  // HANDLERS DE STREAM (Delegados a EventStreamManager)
  // ===========================================================================

  Future<void> _handleStartListening(Emitter<ListenerState> emit) async {
    emit(const ListenerState.loading());

    final result = await _streamManager.startListening(
      onEvent: (event) => add(ListenerEvent.domainEventReceived(event)),
      onError: (error) => add(ListenerEvent.streamError(error)),
    );

    switch (result) {
      case Success():
        emit(const ListenerState.data());
      case Failure(:final error):
        emit(ListenerState.error(error: error));
    }
  }

  Future<void> _handleStopListening(Emitter<ListenerState> emit) async {
    await _streamManager.stopListening();
    emit(const ListenerState.initial());
  }

  // ===========================================================================
  // HANDLERS DE DOMAIN EVENTS (Delegados a DomainEventDispatcher)
  // ===========================================================================

  void _handleDomainEventReceived(
    DomainEvent event,
    Emitter<ListenerState> emit,
  ) {
    final newState = _eventDispatcher.dispatch(event, state);
    if (newState != null) {
      emit(newState);
    }
  }

  // ===========================================================================
  // HANDLERS DE COMANDOS (Delegados a UseCases)
  // ===========================================================================

  Future<void> _handleUpdateEstadoPedido(
    UpdateEstadoPedido event,
    Emitter<ListenerState> emit,
  ) async {
    final result = await _updateEstadoUseCase.execute(
      idPedido: event.idPedido,
      idMesa: event.idMesa,
      nuevoEstadoRaw: event.nuevoEstado,
    );

    if (result case Failure(:final error)) {
      emit(ListenerState.error(error: error));
    }
  }

  Future<void> _handleUpdateEnMarchaPedido(
    UpdateEnMarchaPedido event,
    Emitter<ListenerState> emit,
  ) async {
    final result = await _updateEnMarchaUseCase.execute(
      idPedido: event.idPedido,
      idMesa: event.idMesa,
      enMarcha: event.enMarcha,
    );

    if (result case Failure(:final error)) {
      emit(ListenerState.error(error: error));
    }
  }

  // ===========================================================================
  // ERROR HANDLING
  // ===========================================================================

  void _handleStreamError(RepositoryError error, Emitter<ListenerState> emit) {
    log('❌ [ListenerBloc] Stream Error: $error');
    emit(ListenerState.error(error: error));
  }

  // ===========================================================================
  // LIFECYCLE
  // ===========================================================================

  @override
  Future<void> close() async {
    await _streamManager.dispose();
    return super.close();
  }
}
