import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/data/repositories/remote/listener_repository.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido_entity.dart';
import 'package:qribar_cocina/domain/entities/product/product_entity.dart';
import 'package:qribar_cocina/domain/use_cases/filter_pedidos_for_cocina_use_case.dart';
import 'package:qribar_cocina/domain/value_objects/categoria_producto/categoria_producto.dart';
import 'package:qribar_cocina/shared/utils/event_stream_manager.dart';

part 'listener_bloc.freezed.dart';
part 'listener_event.dart';
part 'listener_state.dart';

/// An [abstract class] that serves as the contract for a Bloc responsible
/// for managing real-time data listeners and handling application-wide
/// events related to products, categories, and orders.
///
/// This class orchestrates interactions with the [ListenerRepository] and
/// handles authentication status. Concrete implementations will extend this.
abstract class ListenerBloc extends Bloc<ListenerEvent, ListenerState> {
  final ListenerRepository _repository;
  final EventStreamManager _eventStream;
  final FilterPedidosForCocinaUseCase _filterPedidosUseCase;

  ListenerBloc({required ListenerRepository repository})
    : _repository = repository,
      _eventStream = EventStreamManager(repository),
      _filterPedidosUseCase = FilterPedidosForCocinaUseCaseImpl(),
      super(const ListenerState.initial()) {
    on<_StartListening>(_onStartListening);
    on<_Productos>(_onProductos);
    on<_Pedidos>(_onPedidos);
    on<_Categorias>(_onCategorias);
    on<_UpdateEstadoPedido>(_onUpdateEstadoPedido);
    on<_UpdateEnMarchaPedido>(_onUpdateEnMarchaPedido);
    on<_StreamError>(_onStreamError);
  }

  Future<void> _onStartListening(
    _StartListening event,
    Emitter<ListenerState> emit,
  ) async {
    emit(const ListenerState.loading());

    try {
      final result = await _eventStream.initializeListeners(
        onEvent: (e) => add(e),
        onError: (error, stackTrace) {
          add(
            ListenerEvent.streamError(
              RepositoryError.fromDataSourceError(
                NetworkError.fromException(error),
              ),
            ),
          );
          log('Stream error: $error', stackTrace: stackTrace);
        },
      );

      result.when(
        success: (_) => emit(const ListenerState.success()),
        failure: (error) => emit(ListenerState.error(error: error)),
      );
    } catch (e) {
      final repoError = RepositoryError.fromDataSourceError(
        NetworkError.fromException(e),
      );
      emit(ListenerState.error(error: repoError));
      log('StartListening failed: $e');
    }
  }

  void _onProductos(_Productos event, Emitter<ListenerState> emit) {
    try {
      state.maybeMap(
        data: (dataState) => emit(
          dataState.copyWith(productos: List.unmodifiable(event.productos)),
        ),
        orElse: () => emit(
          ListenerState.data(
            productos: List.unmodifiable(event.productos),
            pedidos: [],
            categorias: [],
          ),
        ),
      );
    } catch (e) {
      final repoError = RepositoryError.fromDataSourceError(
        NetworkError.fromException(e),
      );
      emit(ListenerState.error(error: repoError));
    }
  }

  void _onPedidos(_Pedidos event, Emitter<ListenerState> emit) {
    try {
      // 🚨 1. Ejecutar el Caso de Uso: obtener solo los pedidos relevantes para la cocina
      final List<PedidoEntity> pedidosFiltrados = _filterPedidosUseCase.execute(
        event.pedidos,
      );

      state.maybeMap(
        data: (dataState) {
          emit(
            dataState.copyWith(pedidos: List.unmodifiable(pedidosFiltrados)),
          );
        },
        orElse: () {
          log('Pedidos recibido en estado no Data, ignorando.');
        },
      );
    } catch (e) {
      final repoError = RepositoryError.fromDataSourceError(
        NetworkError.fromException(e),
      );
      emit(ListenerState.error(error: repoError));
    }
  }

  void _onCategorias(_Categorias event, Emitter<ListenerState> emit) {
    try {
      final currentState = state;
      if (currentState is _DataState) {
        emit(
          currentState.copyWith(
            categorias: List.unmodifiable(event.categorias),
          ),
        );
      } else {
        // Si no hay estado data, creamos uno nuevo
        log('Categorias recibido en estado no Data, ignorando.');
      }
    } catch (e) {
      final repoError = RepositoryError.fromDataSourceError(
        NetworkError.fromException(e),
      );
      emit(ListenerState.error(error: repoError));
    }
  }

  Future<void> _onUpdateEstadoPedido(
    _UpdateEstadoPedido event,
    Emitter<ListenerState> emit,
  ) async {
    try {
      final Result<void> result = await _repository.updateEstadoPedido(
        mesa: event.mesa,
        idPedido: event.idPedido,
        nuevoEstado: event.nuevoEstado,
      );

      result.when(
        success: (_) {},
        failure: (error) => emit(ListenerState.error(error: error)),
      );
    } catch (e) {
      final repoError = RepositoryError.fromDataSourceError(
        NetworkError.fromException(e),
      );
      emit(ListenerState.error(error: repoError));
    }
  }

  Future<void> _onUpdateEnMarchaPedido(
    _UpdateEnMarchaPedido event,
    Emitter<ListenerState> emit,
  ) async {
    try {
      final Result<void> result = await _repository.updateEnMarchaPedido(
        mesa: event.mesa,
        idPedido: event.idPedido,
        enMarcha: event.enMarcha,
      );
      result.whenOrNull(
        failure: (error) => emit(ListenerState.error(error: error)),
      );
    } catch (e) {
      final repoError = RepositoryError.fromDataSourceError(
        NetworkError.fromException(e),
      );
      emit(ListenerState.error(error: repoError));
    }
  }

  void _onStreamError(_StreamError event, Emitter<ListenerState> emit) {
    emit(ListenerState.error(error: event.error));
  }

  @override
  Future<void> close() async {
    await _eventStream.dispose();
    await _repository.dispose();
    return super.close();
  }
}
