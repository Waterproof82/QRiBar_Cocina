// data/data_sources/remote/listeners_remote_data_source_impl.dart
//
// ✅ REFACTORIZADO: Cumple SRP, DIP y Clean Architecture
// - Usa mappers separados para cada tipo de datos
// - Usa factories de streams reutilizables
// - Sin side effects en .map()
// - Sin código duplicado

import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:qribar_cocina/app/enums/db_path.dart';
import 'package:qribar_cocina/app/types/errors/converters/error_converter.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/data/data_sources/local/id_bar_reader.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source.dart';
import 'package:qribar_cocina/data/data_sources/remote/mappers/category_firebase_mapper.dart';
import 'package:qribar_cocina/data/data_sources/remote/mappers/firebase_data_cleaner.dart';
import 'package:qribar_cocina/data/data_sources/remote/mappers/order_firebase_mapper.dart';
import 'package:qribar_cocina/data/data_sources/remote/mappers/product_firebase_mapper.dart';
import 'package:qribar_cocina/data/data_sources/remote/streams/cached_firebase_stream.dart';
import 'package:qribar_cocina/data/data_sources/remote/streams/orders_firebase_stream.dart';
import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart';

/// 🛡️ Implementación de la Fuente de Datos Remota.
///
/// Responsabilidad ÚNICA (SRP): Orquestar la creación de streams de Firebase.
/// Delega la transformación de datos a los Mappers.
/// Delega la creación de streams a las Factories.
///
/// Principios aplicados:
/// - SRP: Solo orquesta, no transforma datos
/// - DIP: Depende de abstracciones (Mappers, Factories)
/// - DRY: Reutiliza CachedFirebaseStreamFactory
final class ListenersRemoteDataSourceImpl implements ListenersRemoteDataSource {
  ListenersRemoteDataSourceImpl({
    required FirebaseDatabase database,
    required IdBarReader idBarReader,
  }) : _database = database,
       _idBarReader = idBarReader,
       _cleaner = const FirebaseDataCleaner(),
       _streamFactory = CachedFirebaseStreamFactory() {
    // Inicializa los mappers con el cleaner compartido
    _productMapper = ProductFirebaseMapper(cleaner: _cleaner);
    _categoryMapper = CategoryFirebaseMapper(cleaner: _cleaner);
    _orderMapper = OrderFirebaseMapper(cleaner: _cleaner);
    _ordersStreamFactory = OrdersFirebaseStreamFactory(mapper: _orderMapper);
  }

  final FirebaseDatabase _database;
  final IdBarReader _idBarReader;

  // --- DEPENDENCIAS (Inyectadas o creadas) ---
  final FirebaseDataCleaner _cleaner;
  final CachedFirebaseStreamFactory _streamFactory;

  late final ProductFirebaseMapper _productMapper;
  late final CategoryFirebaseMapper _categoryMapper;
  late final OrderFirebaseMapper _orderMapper;
  late final OrdersFirebaseStreamFactory _ordersStreamFactory;

  // --- PATH HELPER ---
  String get _idBar {
    if (!_idBarReader.hasIdBar) {
      throw StateError('idBar no inicializado en ListenersRemoteDataSource');
    }
    return _idBarReader.idBar;
  }

  // ===========================================================================
  // IMPLEMENTACIÓN DE STREAMS DE LECTURA
  // ===========================================================================

  @override
  Stream<FirebaseChangeDto> get rawProductsStream {
    final ref = _database.ref(DbPath.products.withId(_idBar));

    return _streamFactory.createStream(
      ref: ref,
      config: CachedStreamConfig(
        dataKey: DbPath.products.path,
        mapper: _productMapper.mapEvent,
      ),
    );
  }

  @override
  Stream<FirebaseChangeDto> get rawCategoriesStream {
    final ref = _database.ref(
      DbPath.localSheet.nested(_idBar, DbPath.categoryProducts),
    );

    return _streamFactory.createStream(
      ref: ref,
      config: CachedStreamConfig(
        dataKey: DbPath.categories.path,
        mapper: _categoryMapper.mapEvent,
      ),
    );
  }

  @override
  Stream<FirebaseChangeDto> get rawOrdersStream {
    final ref = _database.ref(DbPath.ordersManagement.withId(_idBar));

    return _ordersStreamFactory.createStream(ref: ref);
  }

  @override
  Stream<FirebaseChangeDto> get rawTablesStream {
    final ref = _database.ref(DbPath.localManagement.withId(_idBar));

    return _streamFactory.createStream(
      ref: ref,
      config: CachedStreamConfig(
        dataKey: DbPath.tables.path,
        mapper:
            _categoryMapper.mapEvent, // Las mesas usan el mismo mapper simple
      ),
    );
  }

  // ===========================================================================
  // IMPLEMENTACIÓN DE COMANDOS Y CONTROL
  // ===========================================================================

  @override
  Future<Result<void>> initializeListeners() async {
    try {
      final _ = _idBar; // Valida que existe
      return const Result.success(null);
    } catch (e) {
      return ErrorConverter.instance.toFailure(e);
    }
  }

  @override
  Future<Result<void>> updateEstadoPedido({
    required String mesa,
    required String idPedido,
    required String nuevoEstado,
  }) async {
    try {
      final ref = _database.ref(
        '${DbPath.ordersManagement.withId(_idBar)}/$mesa/$idPedido',
      );
      await ref.update({'estado_linea': nuevoEstado});
      return const Result.success(null);
    } catch (error) {
      return ErrorConverter.instance.toFailure(error);
    }
  }

  @override
  Future<Result<void>> updateEnMarchaPedido({
    required String mesa,
    required String idPedido,
    required bool enMarcha,
  }) async {
    try {
      final ref = _database.ref(
        '${DbPath.ordersManagement.withId(_idBar)}/$mesa/$idPedido',
      );
      await ref.update({'en_marcha': enMarcha});
      return const Result.success(null);
    } catch (error) {
      return ErrorConverter.instance.toFailure(error);
    }
  }

  @override
  Future<void> dispose() async {
    // La cancelación la gestiona el suscriptor (ListenerAdapter)
  }
}
