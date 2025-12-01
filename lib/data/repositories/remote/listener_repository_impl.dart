// data/repositories/remote/listener_repository_impl.dart
//
// ✅ REFACTORIZADO: Cumple SRP, DIP, ISP y Clean Architecture
// - Usa ReactiveCache para gestión de cachés (SRP)
// - Usa FirebaseDataNormalizer para transformación (SRP)
// - Usa interfaces segregadas del DataSource (ISP)
// - Depende de abstracciones inyectadas (DIP)

import 'dart:async';
import 'dart:developer';

import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
// Data Sources - Interfaces Segregadas (ISP)
import 'package:qribar_cocina/data/data_sources/local/id_bar_data_source.dart';
import 'package:qribar_cocina/data/data_sources/remote/contracts/contracts.dart';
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
// Domain Ports
import 'package:qribar_cocina/domain/ports/event_source_port.dart';
import 'package:qribar_cocina/domain/ports/pedido_command_port.dart';
import 'package:qribar_cocina/domain/value_objects/estado_pedido/estado_pedido.dart';
// RxDart
import 'package:rxdart/rxdart.dart';

/// 🎯 Implementación del Repositorio que orquesta la consistencia de datos.
///
/// Responsabilidad ÚNICA (SRP): Orquestar streams y sincronización.
/// Delega:
/// - Normalización de datos → FirebaseDataNormalizer
/// - Gestión de cachés → ReactiveCache<K, V>
/// - Transformación a eventos → DomainEventMapper
///
/// Principios aplicados:
/// - SRP: Solo orquesta, no transforma ni cachea directamente
/// - DIP: Depende de abstracciones (interfaces)
/// - ISP: Usa interfaces segregadas del DataSource
final class ListenerRepositoryImpl
    implements EventSourcePort, PedidoCommandPort {
  ListenerRepositoryImpl({
    required StaticDataStreamsContract staticStreams,
    required DynamicDataStreamsContract dynamicStreams,
    required OrderCommandsContract orderCommands,
    required DataSourceLifecycleContract lifecycle,
    required DomainEventMapper eventMapper,
    FirebaseDataNormalizer? normalizer,
  }) : _staticStreams = staticStreams,
       _dynamicStreams = dynamicStreams,
       _orderCommands = orderCommands,
       _lifecycle = lifecycle,
       _eventMapper = eventMapper,
       _normalizer = normalizer ?? const FirebaseDataNormalizer();

  // --- DEPENDENCIAS SEGREGADAS (ISP) ---
  final StaticDataStreamsContract _staticStreams;
  final DynamicDataStreamsContract _dynamicStreams;
  final OrderCommandsContract _orderCommands;
  final DataSourceLifecycleContract _lifecycle;
  final DomainEventMapper _eventMapper;
  final FirebaseDataNormalizer _normalizer;

  // --- ESTADO INTERNO ---
  final StreamController<DomainEvent> _eventAggregator =
      StreamController.broadcast();
  final List<StreamSubscription> _subscriptions = [];

  // ⭐ CACHÉS REACTIVAS (Delegadas a ReactiveCache)
  final ReactiveCache<String, Product> _productsCache = ReactiveCache();
  final ReactiveCache<String, CategoriaProducto> _categoriesCache =
      ReactiveCache();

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
      final initResult = await _lifecycle.initializeListeners();

      final error = initResult.maybeWhen(failure: (e) => e, orElse: () => null);
      if (error != null) return Result.failure(error: error);

      log('🔄 [Repo] Iniciando streams reactivos...');

      _setupProductsStream();
      _setupCategoriesStream();
      _setupOrdersStream();

      log('✅ [Repo] Streams reactivos configurados correctamente.');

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

  // --- MAPPERS (Transformación pura) ---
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
      log('💾 [Repo] Caché Productos: ${_productsCache.value.length}');
    }
    _eventAggregator.add(event);
  }

  void _handleCategoriesEvent(DomainEvent event) {
    if (event is CategoriasRecibidas) {
      _categoriesCache.updateFromList(event.categorias, (c) => c.id);
      log('💾 [Repo] Caché Categorías: ${_categoriesCache.value.length}');
    }
    _eventAggregator.add(event);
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
  // 3️⃣ LIMPIEZA
  // ===========================================================================

  @override
  Future<void> dispose() async {
    log('🧹 [Repo] Liberando recursos...');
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
