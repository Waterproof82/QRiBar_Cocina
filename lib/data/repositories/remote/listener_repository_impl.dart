// data/repositories/remote/listener_repository_impl.dart

import 'dart:async';
import 'dart:developer';

import 'package:firebase_database/firebase_database.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
// Data Sources
import 'package:qribar_cocina/data/data_sources/local/id_bar_data_source.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source_contract.dart';
// DTOs
import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart';
// Mapper & Events
import 'package:qribar_cocina/data/mappers/domain_event_mapper.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
// Domain Entities (Necesarias para la Caché)
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';
// Domain Ports
import 'package:qribar_cocina/domain/ports/event_source_port.dart';
import 'package:qribar_cocina/domain/ports/pedido_command_port.dart';
import 'package:qribar_cocina/domain/value_objects/estado_pedido/estado_pedido.dart';

/// Implementación del Repositorio que orquesta la consistencia de datos.
///
/// Responsabilidades (SRP):
/// 1. Gatekeeper: Asegura que el Dominio nunca reciba Pedidos sin Productos/Categorías.
/// 2. Data Enrichment: Mantiene una caché de maestros para cruzar datos con los pedidos.
final class ListenerRepositoryImpl
    implements EventSourcePort, PedidoCommandPort {
  // --- DEPENDENCIAS ---
  final FirebaseDatabase _database;
  final ListenersRemoteDataSourceContract _dataSource;
  final DomainEventMapper _eventMapper;

  // --- ESTADO INTERNO ---
  final StreamController<DomainEvent> _eventAggregator =
      StreamController.broadcast();
  final List<StreamSubscription> _subscriptions = [];

  // ⭐ CACHÉ DE MAESTROS (Memoria de Infraestructura)
  // Fundamental para poder calcular el 'envío' (Cocina/Barra) al recibir pedidos.
  Map<String, Product> _productCache = {};
  Map<String, CategoriaProducto> _categoryCache = {};

  ListenerRepositoryImpl({
    required FirebaseDatabase database,
    required ListenersRemoteDataSourceContract dataSource,
    required DomainEventMapper eventMapper,
  }) : _database = database,
       _dataSource = dataSource,
       _eventMapper = eventMapper;

  String get _idBar {
    if (!IdBarDataSource.instance.hasIdBar) {
      throw StateError('❌ [Repo] Intento de acceso sin idBar autenticado.');
    }
    return IdBarDataSource.instance.idBar;
  }

  // ===========================================================================
  // 1️⃣ IMPLEMENTACIÓN DE EVENTSOURCEPORT (Lectura / Streams)
  // ===========================================================================

  @override
  Stream<DomainEvent> get domainEventsStream => _eventAggregator.stream;

  @override
  Future<Result<void>> initializeListeners() async {
    if (!IdBarDataSource.instance.hasIdBar) {
      return const Result.failure(error: RepositoryError.authExpired());
    }

    await _disposeSubscriptions();

    try {
      log('🔄 [Repo] Conectando DataSource...');
      final initResult = await _dataSource.initializeListeners();

      final error = initResult.maybeWhen(failure: (e) => e, orElse: () => null);
      if (error != null) return Result.failure(error: error);

      log('🔒 [Repo] Iniciando carga secuencial (Gatekeeper Pattern)...');

      final productsReady = Completer<void>();
      final categoriesReady = Completer<void>();

      // --- A. PRODUCTOS (Maestro) ---
      // Tipamos el stream para usar FirebaseChangeDto
      final Stream<FirebaseChangeDto> prodStream =
          _dataSource.rawProductsStream;

      _subscriptions.add(
        prodStream
            .map((dto) {
              final rawData = _convertListToIdMap(dto.data?['productos']);
              final event = _eventMapper.mapProducts(rawData);

              // 💾 SIDE EFFECT: Actualizar Caché Local
              if (event is ProductosRecibidos) {
                _productCache = {for (final p in event.productos) p.id: p};
                // log('💾 [Repo] Caché Productos actualizada: ${_productCache.length}');
              }
              return event;
            })
            .listen((event) {
              _eventAggregator.add(event);
              if (!productsReady.isCompleted) productsReady.complete();
            }, onError: _eventAggregator.addError),
      );

      // --- B. CATEGORÍAS (Maestro) ---
      final Stream<FirebaseChangeDto> catStream =
          _dataSource.rawCategoriesStream;

      _subscriptions.add(
        catStream
            .map((dto) {
              final rawData = _convertListToIdMap(dto.data?['categorias']);
              final event = _eventMapper.mapCategories(rawData);

              // 💾 SIDE EFFECT: Actualizar Caché Local
              if (event is CategoriasRecibidas) {
                _categoryCache = {for (final c in event.categorias) c.id: c};
                // log('💾 [Repo] Caché Categorías actualizada: ${_categoryCache.length}');
              }
              return event;
            })
            .listen((event) {
              _eventAggregator.add(event);
              if (!categoriesReady.isCompleted) categoriesReady.complete();
            }, onError: _eventAggregator.addError),
      );

      // --- C. BARRERA DE SINCRONIZACIÓN ---
      await Future.wait([productsReady.future, categoriesReady.future]).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          log(
            '⚠️ [Repo] Timeout esperando maestros. Se abrirá el flujo de pedidos de todos modos.',
          );
          return [];
        },
      );

      log(
        '🔓 [Repo] Maestros cargados y cacheados. Abriendo compuerta de Pedidos...',
      );

      // --- D. PEDIDOS (Dependiente) ---
      final Stream<FirebaseChangeDto> orderStream = _dataSource.rawOrdersStream;

      _subscriptions.add(
        orderStream
            .map((dto) {
              final rawData = _convertListToIdMap(dto.data?['pedidos']);

              return _eventMapper.mapOrders(
                rawData,
                productCache: _productCache, // ✅
                categoryCache: _categoryCache, // ✅
              );
            })
            .listen((event) {
              _eventAggregator.add(event);
            }, onError: _eventAggregator.addError),
      );

      return const Result.success(null);
    } catch (e, s) {
      log('❌ [Repo] Error fatal inicializando: $e', stackTrace: s);
      await _disposeSubscriptions();
      return Result.failure(
        error: RepositoryError.fromDataSourceError(
          NetworkError.fromException(e),
        ),
      );
    }
  }

  // ===========================================================================
  // 2️⃣ IMPLEMENTACIÓN DE PEDIDOCOMMANDPORT (Escritura)
  // ===========================================================================

  @override
  Future<Result<void>> updateEstadoPedido({
    required String idPedido,
    required String idMesa,
    required EstadoPedido nuevoEstado,
  }) async {
    try {
      final ref = _database.ref('gestion_pedidos/$_idBar/$idMesa/$idPedido');

      await ref.update({'estado_linea': nuevoEstado.dbValue});

      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        error: RepositoryError.fromDataSourceError(
          NetworkError.fromException(e),
        ),
      );
    }
  }

  @override
  Future<Result<void>> updateEnMarchaPedido({
    required String idPedido,
    required String idMesa,
    required bool enMarcha,
  }) async {
    try {
      final ref = _database.ref('gestion_pedidos/$_idBar/$idMesa/$idPedido');

      await ref.update({'en_marcha': enMarcha});
      return const Result.success(null);
    } catch (e) {
      return Result.failure(
        error: RepositoryError.fromDataSourceError(
          NetworkError.fromException(e),
        ),
      );
    }
  }

  // ===========================================================================
  // 3️⃣ HELPERS Y LIMPIEZA
  // ===========================================================================

  @override
  Future<void> dispose() async {
    log('🧹 [Repo] Liberando recursos...');
    await _disposeSubscriptions();
    await _eventAggregator.close();
    await _dataSource.dispose();
  }

  Future<void> _disposeSubscriptions() async {
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();
  }

  /// Normaliza Mapas/Listas de Firebase a Map<ID, Data>
  Map<String, dynamic> _convertListToIdMap(dynamic rawData) {
    if (rawData == null) return {};
    final Map<String, dynamic> result = {};

    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map) {
          final mapItem = Map<String, dynamic>.from(
            item.map((k, v) => MapEntry(k.toString(), v)),
          );
          final id = mapItem['id']?.toString();
          if (id != null) result[id] = mapItem;
        }
      }
    } else if (rawData is Map) {
      for (final entry in rawData.entries) {
        if (entry.value is Map) {
          final mapItem = Map<String, dynamic>.from(
            (entry.value as Map).map((k, v) => MapEntry(k.toString(), v)),
          );
          final id = mapItem['id']?.toString() ?? entry.key.toString();
          result[id] = mapItem;
        }
      }
    }
    return result;
  }
}
