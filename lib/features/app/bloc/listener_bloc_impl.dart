// features/app/bloc/listener_bloc_impl.dart

import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
// Domain
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';
import 'package:qribar_cocina/domain/ports/event_source_port.dart';
import 'package:qribar_cocina/domain/use_cases/filter_pedidos_for_cocina_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case.dart';
// Bloc Contract
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart';
import 'package:qribar_cocina/features/app/bloc/listener_event.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';

final class ListenerBlocImpl extends ListenerBloc {
  final EventSourcePort _eventSource;
  final FilterPedidosForCocinaUseCase _filterPedidosUseCase;
  final UpdatePedidoEstadoUseCase _updateEstadoUseCase;
  final UpdateEnMarchaPedidoUseCase _updateEnMarchaUseCase;

  StreamSubscription<DomainEvent>? _domainSubscription;

  ListenerBlocImpl({
    required EventSourcePort eventSource,
    required FilterPedidosForCocinaUseCase filterPedidosUseCase,
    required UpdatePedidoEstadoUseCase updateEstadoUseCase,
    required UpdateEnMarchaPedidoUseCase updateEnMarchaUseCase,
  }) : _eventSource = eventSource,
       _filterPedidosUseCase = filterPedidosUseCase,
       _updateEstadoUseCase = updateEstadoUseCase,
       _updateEnMarchaUseCase = updateEnMarchaUseCase,
       super(const ListenerState.initial()) {
    on<ListenerEvent>(_onEvent);
  }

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

  Future<void> _handleStartListening(Emitter<ListenerState> emit) async {
    emit(const ListenerState.loading());

    final result = await _eventSource.initializeListeners();

    result.when(
      success: (_) {
        _domainSubscription?.cancel();
        _domainSubscription = _eventSource.domainEventsStream.listen(
          (event) => add(ListenerEvent.domainEventReceived(event)),
          onError: (Object error) {
            // Conversión segura de errores
            final repoError = RepositoryError.fromDataSourceError(
              NetworkError.fromException(error),
            );
            add(ListenerEvent.streamError(repoError));
          },
        );

        // Inicializamos con listas vacías si aún no tenemos datos
        emit(const ListenerState.data());
      },
      failure: (error) => emit(ListenerState.error(error: error)),
    );
  }

  void _handleDomainEventReceived(
    DomainEvent event,
    Emitter<ListenerState> emit,
  ) {
    switch (event) {
      case final ProductosRecibidos e:
        _handleProductos(e.productos, emit);
      case final CategoriasRecibidas e:
        _handleCategorias(e.categorias, emit);
      case final PedidosActualizados e:
        _handlePedidos(e.pedidos, emit);
    }
  }

  void _handleProductos(
    List<Product> incomingProducts,
    Emitter<ListenerState> emit,
  ) {
    if (state is! DataListenerState) return;
    final currentState = state as DataListenerState;

    // 1. Convertir lista actual a Mapa para búsqueda O(1)
    final Map<String, Product> productMap = {
      for (final p in currentState.productos) p.id: p,
    };

    // 2. Upsert (Actualizar o Insertar) con la lista entrante COMPLETA
    for (final p in incomingProducts) {
      productMap[p.id] = p;
    }

    emit(
      currentState.copyWith(productos: List.unmodifiable(productMap.values)),
    );

    log('📦 [Bloc] Productos actualizados. Total: ${productMap.length}');
  }

  void _handleCategorias(
    List<CategoriaProducto> incomingCategories,
    Emitter<ListenerState> emit,
  ) {
    if (state is! DataListenerState) return;
    final currentState = state as DataListenerState;

    // Las categorías suelen ser maestros estáticos, reemplazo total suele ser seguro,
    // pero usamos Merge por consistencia.
    final Map<String, CategoriaProducto> catMap = {
      for (final c in currentState.categorias) c.id: c,
    };

    for (final c in incomingCategories) {
      catMap[c.id] = c;
    }

    emit(currentState.copyWith(categorias: List.unmodifiable(catMap.values)));
  }

  void _handlePedidos(
    List<Pedido> incomingPedidos,
    Emitter<ListenerState> emit,
  ) {
    if (state is! DataListenerState) return;
    final currentState = state as DataListenerState;

    // 1. Filtrar primero (UseCase)
    // Si el pedido fue borrado, NO vendrá en incomingPedidos, por lo que
    // tampoco estará en pedidosFiltrados.
    final pedidosFiltrados = _filterPedidosUseCase.execute(incomingPedidos);

    // ❌ LÓGICA ANTIGUA (MERGE / ACUMULACIÓN)
    /*
    final Map<String, Pedido> pedidoMap = {
      for (final p in currentState.pedidos) p.id: p
    };
    for (final p in pedidosFiltrados) {
      pedidoMap[p.id] = p;
    }
    emit(currentState.copyWith(
      pedidos: List.unmodifiable(pedidoMap.values),
    ));
    */

    // ✅ LÓGICA NUEVA (REEMPLAZO / SINGLE SOURCE OF TRUTH)
    // Asumimos que el Mapper y el Repo nos envían la lista TOTAL de pedidos activos.
    // Al asignar directamente, los que no estén en la lista desaparecen.
    emit(currentState.copyWith(pedidos: List.unmodifiable(pedidosFiltrados)));

    // log('👨‍🍳 [Bloc] Pedidos en cocina actualizados: ${pedidosFiltrados.length}');
  }

  // ===========================================================================
  // HANDLERS DE COMANDOS
  // ===========================================================================

  Future<void> _handleUpdateEstadoPedido(
    dynamic event, // Aquí Freezed ya nos dio el objeto específico en el map()
    Emitter<ListenerState> emit,
  ) async {
    // Nota: Al usar event.map arriba, 'event' aquí ya es el tipo correcto (_UpdateEstadoPedido)
    // Pero como lo pasaste como 'e', accedemos a sus propiedades.

    final result = await _updateEstadoUseCase.execute(
      idPedido: event.idPedido,
      idMesa: event.idMesa,
      nuevoEstadoRaw: event.nuevoEstado,
    );

    result.when(
      success: (_) {
        // UI Optimista: Podrías actualizar el estado localmente aquí inmediatamente
        // para que la UI se sienta instantánea, pero esperaremos al evento de Firebase
        // para mantener la Single Source of Truth.
      },
      failure: (error) => emit(ListenerState.error(error: error)),
    );
  }

  Future<void> _handleUpdateEnMarchaPedido(
    dynamic event,
    Emitter<ListenerState> emit,
  ) async {
    final result = await _updateEnMarchaUseCase.execute(
      idPedido: event.idPedido,
      idMesa: event.idMesa,
      enMarcha: event.enMarcha,
    );

    result.whenOrNull(
      failure: (error) => emit(ListenerState.error(error: error)),
    );
  }

  void _handleStreamError(RepositoryError error, Emitter<ListenerState> emit) {
    log('❌ [Bloc] Stream Error: $error');
    emit(ListenerState.error(error: error));
  }

  Future<void> _handleStopListening(Emitter<ListenerState> emit) async {
    log('🛑 [Bloc] Deteniendo listeners...');
    await _domainSubscription?.cancel();
    _domainSubscription = null;
    await _eventSource.dispose();
    emit(const ListenerState.initial());
  }

  @override
  Future<void> close() async {
    await _domainSubscription?.cancel();
    await _eventSource.dispose();
    return super.close();
  }
}
