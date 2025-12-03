// data/repositories/remote/listener_repository_impl.dart
//
// ✅ REFACTORED: Complies with SRP, DIP, ISP and Clean Architecture
// - Uses ReactiveCache for cache management (SRP)
// - Uses FirebaseDataNormalizer for transformation (SRP)
// - Uses segregated interfaces from DataSource (ISP)
// - Depends on injected abstractions (DIP)

import 'dart:async';
import 'dart:developer';

import 'package:qribar_cocina/app/types/errors/converters/error_converter.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
// Data Sources - Segregated Interfaces (ISP)
import 'package:qribar_cocina/data/data_sources/local/id_bar_reader.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source.dart';
// DTOs
import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart';
// Mapper & Events
import 'package:qribar_cocina/data/mappers/domain_event_mapper.dart';
// Helpers (SRP)
import 'package:qribar_cocina/data/repositories/remote/helpers/helpers.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
// Domain Entities
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';
// Domain Repositories
import 'package:qribar_cocina/domain/repositories/event_source_repository.dart';
import 'package:qribar_cocina/domain/repositories/pedido_command_repository.dart';
import 'package:qribar_cocina/domain/value_objects/estado_pedido/estado_pedido.dart';
// RxDart
import 'package:rxdart/rxdart.dart';

/// 🎯 Repository implementation for domain events and commands.
///
/// Single Responsibility (SRP): Orchestrate streams and synchronization.
/// Delegates:
/// - Data normalization → FirebaseDataNormalizer
/// - Cache management → ReactiveCache<K, V>
/// - Transformation to events → DomainEventMapper
///
/// Applied principles:
/// - SRP: Only orchestrates, doesn't transform or cache directly
/// - DIP: Depends on abstractions (interfaces)
/// - ISP: Uses segregated interfaces from DataSource
final class ListenerRepositoryImpl
    implements EventSourceRepository, PedidoCommandRepository {
  ListenerRepositoryImpl({
    required StaticDataStreams staticStreams,
    required DynamicDataStreams dynamicStreams,
    required OrderCommands orderCommands,
    required DataSourceLifecycle lifecycle,
    required DomainEventMapper eventMapper,
    required IdBarReader idBarReader,
    FirebaseDataNormalizer? normalizer,
  }) : _staticStreams = staticStreams,
       _dynamicStreams = dynamicStreams,
       _orderCommands = orderCommands,
       _lifecycle = lifecycle,
       _eventMapper = eventMapper,
       _idBarReader = idBarReader,
       _normalizer = normalizer ?? const FirebaseDataNormalizer();

  // --- SEGREGATED DEPENDENCIES (ISP) ---
  final StaticDataStreams _staticStreams;
  final DynamicDataStreams _dynamicStreams;
  final OrderCommands _orderCommands;
  final DataSourceLifecycle _lifecycle;
  final DomainEventMapper _eventMapper;
  final IdBarReader _idBarReader;
  final FirebaseDataNormalizer _normalizer;

  // --- INTERNAL STATE ---
  final StreamController<DomainEvent> _eventAggregator =
      StreamController.broadcast();
  final List<StreamSubscription> _subscriptions = [];

  // ⭐ REACTIVE CACHES (Delegated to ReactiveCache)
  final ReactiveCache<String, Product> _productsCache = ReactiveCache();
  final ReactiveCache<String, CategoriaProducto> _categoriesCache =
      ReactiveCache();

  // ===========================================================================
  // 1️⃣ EVENTSOURCEREPOSITORY IMPLEMENTATION (Read / Streams)
  // ===========================================================================

  @override
  Stream<DomainEvent> get domainEventsStream => _eventAggregator.stream;

  @override
  Future<Result<void>> initializeListeners() async {
    if (!_idBarReader.hasIdBar) {
      return const Result.failure(error: RepositoryError.authExpired());
    }

    await _disposeSubscriptions();

    try {
      log('🔄 [Repo] Connecting DataSource...');
      final initResult = await _lifecycle.initializeListeners();

      final error = initResult.maybeWhen(failure: (e) => e, orElse: () => null);
      if (error != null) return Result.failure(error: error);

      log('🔄 [Repo] Starting reactive streams...');

      _setupProductsStream();
      _setupCategoriesStream();
      _setupOrdersStream();

      log('✅ [Repo] Reactive streams configured successfully.');

      return const Result.success(null);
    } catch (e, s) {
      log('❌ [Repo] Fatal error initializing: $e', stackTrace: s);
      await _disposeSubscriptions();
      return ErrorConverter.instance.toFailure(e);
    }
  }

  void _setupProductsStream() {
    _subscriptions.add(
      _staticStreams.rawProductsStream
          .map((dto) => _mapProductsDto(dto))
          .listen(
            (event) => _handleProductsEvent(event),
            onError: _eventAggregator.addError,
          ),
    );
  }

  void _setupCategoriesStream() {
    _subscriptions.add(
      _staticStreams.rawCategoriesStream
          .map((dto) => _mapCategoriesDto(dto))
          .listen(
            (event) => _handleCategoriesEvent(event),
            onError: _eventAggregator.addError,
          ),
    );
  }

  void _setupOrdersStream() {
    _subscriptions.add(
      Rx.combineLatest3<
            FirebaseChangeDto,
            Map<String, Product>,
            Map<String, CategoriaProducto>,
            DomainEvent
          >(
            _dynamicStreams.rawOrdersStream,
            _productsCache.nonEmptyStream,
            _categoriesCache.nonEmptyStream,
            (orderDto, products, categories) =>
                _mapOrdersDto(orderDto, products, categories),
          )
          .listen(
            (event) => _eventAggregator.add(event),
            onError: _eventAggregator.addError,
          ),
    );
  }

  // --- MAPPERS (Pure transformation) ---
  DomainEvent _mapProductsDto(FirebaseChangeDto dto) {
    final rawData = _normalizer.normalize(dto.data?['productos']);
    return _eventMapper.mapProducts(rawData);
  }

  DomainEvent _mapCategoriesDto(FirebaseChangeDto dto) {
    final rawData = _normalizer.normalize(dto.data?['categorias']);
    return _eventMapper.mapCategories(rawData);
  }

  DomainEvent _mapOrdersDto(
    FirebaseChangeDto dto,
    Map<String, Product> products,
    Map<String, CategoriaProducto> categories,
  ) {
    final rawData = _normalizer.normalize(dto.data?['pedidos']);
    return _eventMapper.mapOrders(
      rawData,
      productCache: products,
      categoryCache: categories,
    );
  }

  // --- HANDLERS (Side effects) ---
  void _handleProductsEvent(DomainEvent event) {
    if (event is ProductosRecibidos) {
      _productsCache.updateFromList(event.productos, (p) => p.id);
      log('💾 [Repo] Products Cache: ${_productsCache.value.length}');
    }
    _eventAggregator.add(event);
  }

  void _handleCategoriesEvent(DomainEvent event) {
    if (event is CategoriasRecibidas) {
      _categoriesCache.updateFromList(event.categorias, (c) => c.id);
      log('💾 [Repo] Categories Cache: ${_categoriesCache.value.length}');
    }
    _eventAggregator.add(event);
  }

  // ===========================================================================
  // 2️⃣ PEDIDOCOMMANDREPOSITORY IMPLEMENTATION (Write)
  // ===========================================================================

  @override
  Future<Result<void>> updateEstadoPedido({
    required String idPedido,
    required String idMesa,
    required EstadoPedido nuevoEstado,
  }) async {
    return _orderCommands.updateEstadoPedido(
      mesa: idMesa,
      idPedido: idPedido,
      nuevoEstado: nuevoEstado.dbValue,
    );
  }

  @override
  Future<Result<void>> updateEnMarchaPedido({
    required String idPedido,
    required String idMesa,
    required bool enMarcha,
  }) async {
    return _orderCommands.updateEnMarchaPedido(
      mesa: idMesa,
      idPedido: idPedido,
      enMarcha: enMarcha,
    );
  }

  // ===========================================================================
  // 3️⃣ CLEANUP
  // ===========================================================================

  @override
  Future<void> dispose() async {
    log('🧹 [Repo] Releasing resources...');
    await _disposeSubscriptions();
    await _productsCache.close();
    await _categoriesCache.close();
    await _eventAggregator.close();
    await _lifecycle.dispose();
  }

  Future<void> _disposeSubscriptions() async {
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();
  }
}
