// data/data_sources/remote/listeners_remote_data_source_impl.dart (CORREGIDO Y LIMPIO)

import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/data/data_sources/local/id_bar_data_source.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source_contract.dart';
import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart';
import 'package:rxdart/rxdart.dart'; // Necesario para la combinación de streams

/// 🛡️ Implementación CONCRETA de la Fuente de Datos Remota.
final class ListenersRemoteDataSourceImpl
    implements ListenersRemoteDataSourceContract {
  ListenersRemoteDataSourceImpl({required FirebaseDatabase database})
    : _database = database;

  final FirebaseDatabase _database;

  // Lógica de path de Infraestructura.
  String get _idBar {
    if (!IdBarDataSource.instance.hasIdBar) {
      throw StateError('idBar no inicializado en ListenersRemoteDataSource');
    }
    return IdBarDataSource.instance.idBar;
  }

  // 💡 Lógica de Firebase: Convierte el evento de BD a nuestro DTO de cambio.
  // Esta función es SOLO para Productos y Categorías.
  FirebaseChangeDto _mapToChangeDto(DatabaseEvent event) {
    final dataMap = event.snapshot.value != null
        ? Map<String, dynamic>.from(
            (event.snapshot.value as Map).map(
              (key, value) => MapEntry(key.toString(), value),
            ),
          )
        : null;

    if (dataMap != null) {
      // --- MODIFIERS (Product) ---
      if (dataMap['modifiers'] is Map) {
        dataMap['modifiers'] = Map<String, dynamic>.from(
          (dataMap['modifiers'] as Map).map(
            (key, value) => MapEntry(key.toString(), value),
          ),
        );
      }

      // --- ALERGENOS (Product) ---
      if (dataMap['alergenos'] is Map) {
        // CORRECCIÓN: Usar .keys en lugar de .values
        dataMap['alergenos'] = (dataMap['alergenos'] as Map)
            .keys // <-- CORREGIDO
            .map((e) => e.toString())
            .toList();
      } else if (dataMap['alergenos'] == null) {
        dataMap['alergenos'] = [];
      }

      // --- COMPLEMENTOS (Product) ---
      if (dataMap['complementos'] is Map) {
        // CORRECCIÓN: Convertir Mapa a Lista inyectando el ID (la clave)
        final Map<dynamic, dynamic> rawComplementos =
            dataMap['complementos'] as Map;

        dataMap['complementos'] = rawComplementos.entries
            .map((entry) {
              if (entry.value is! Map) return null;
              final itemMap = (entry.value as Map).map(
                (k, v) => MapEntry(k.toString(), v),
              );
              itemMap['id'] = entry.key.toString(); // Inyectar ID
              return Map<String, dynamic>.from(itemMap);
            })
            .whereType<Map<String, dynamic>>()
            .toList();
      } else if (dataMap['complementos'] == null) {
        dataMap['complementos'] = [];
      }
    }

    return FirebaseChangeDto(
      type: FirebaseChangeType.values.byName(event.type.name.toLowerCase()),
      key: event.snapshot.key ?? 'unknown',
      data: dataMap,
      collectionPath: event.snapshot.ref.parent?.path ?? 'unknown',
    );
  }

  // --- ACUMULACIÓN Y EMISIÓN DE LISTA COMPLETA DE PRODUCTOS ---
  final List<Map<String, dynamic>> _productsCache = [];

  // --- ACUMULACIÓN Y EMISIÓN DE LISTA COMPLETA DE CATEGORÍAS Y PEDIDOS ---
  final List<Map<String, dynamic>> _categoriesCache = [];
  // ⭐ CORRECCIÓN: El caché de pedidos debe ser por Mesa
  final Map<String, List<Map<String, dynamic>>> _ordersCacheByMesa = {};

  // ⚙️ Helper para crear y combinar los streams de Firebase
  Stream<FirebaseChangeDto> _createChangeStream(String path) {
    final ref = _database.ref('$path/$_idBar');

    // Limpia el cache al iniciar
    _productsCache.clear();

    final addedStream = ref.onChildAdded.map((event) {
      final rawData = _mapToChangeDto(event).data; // Limpia el producto
      if (rawData != null) {
        final dataMap = Map<String, dynamic>.from(rawData);
        final id = event.snapshot.key;
        final idx = _productsCache.indexWhere((p) => p['id'] == id);
        dataMap['id'] = id;
        if (idx >= 0) {
          _productsCache[idx] = dataMap;
        } else {
          _productsCache.add(dataMap);
        }
      }
      // Emite la lista completa
      return FirebaseChangeDto(
        type: FirebaseChangeType.childadded,
        key: '',
        data: {'productos': List<Map<String, dynamic>>.from(_productsCache)},
        collectionPath: ref.path,
      );
    });

    final changedStream = ref.onChildChanged.map((event) {
      final rawData = _mapToChangeDto(event).data; // Limpia el producto
      if (rawData != null) {
        final dataMap = Map<String, dynamic>.from(rawData);
        final id = event.snapshot.key;
        final idx = _productsCache.indexWhere((p) => p['id'] == id);
        dataMap['id'] = id;
        if (idx >= 0) {
          _productsCache[idx] = dataMap;
        } else {
          _productsCache.add(dataMap);
        }
      }
      return FirebaseChangeDto(
        type: FirebaseChangeType.childchanged,
        key: '',
        data: {'productos': List<Map<String, dynamic>>.from(_productsCache)},
        collectionPath: ref.path,
      );
    });

    final removedStream = ref.onChildRemoved.map((event) {
      final id = event.snapshot.key;
      _productsCache.removeWhere((p) => p['id'] == id);
      return FirebaseChangeDto(
        type: FirebaseChangeType.childremoved,
        key: '',
        data: {'productos': List<Map<String, dynamic>>.from(_productsCache)},
        collectionPath: ref.path,
      );
    });

    return Rx.merge([addedStream, changedStream, removedStream]);
  }

  Stream<FirebaseChangeDto> _createCategoriesStream(String path) {
    final ref = _database.ref('$path/$_idBar/categoria_productos');
    _categoriesCache.clear();

    final addedStream = ref.onChildAdded.map((event) {
      final rawData = _mapToChangeDto(event).data; // Limpia la categoría
      if (rawData != null) {
        final dataMap = Map<String, dynamic>.from(rawData);
        final id = event.snapshot.key;
        final idx = _categoriesCache.indexWhere((c) => c['id'] == id);
        dataMap['id'] = id;
        if (idx >= 0) {
          _categoriesCache[idx] = dataMap;
        } else {
          _categoriesCache.add(dataMap);
        }
      }
      return FirebaseChangeDto(
        type: FirebaseChangeType.childadded,
        key: '',
        data: {'categorias': List<Map<String, dynamic>>.from(_categoriesCache)},
        collectionPath: ref.path,
      );
    });

    final changedStream = ref.onChildChanged.map((event) {
      final rawData = _mapToChangeDto(event).data; // Limpia la categoría
      if (rawData != null) {
        final dataMap = Map<String, dynamic>.from(rawData);
        final id = event.snapshot.key;
        final idx = _categoriesCache.indexWhere((c) => c['id'] == id);
        dataMap['id'] = id;
        if (idx >= 0) {
          _categoriesCache[idx] = dataMap;
        } else {
          _categoriesCache.add(dataMap);
        }
      }
      return FirebaseChangeDto(
        type: FirebaseChangeType.childchanged,
        key: '',
        data: {'categorias': List<Map<String, dynamic>>.from(_categoriesCache)},
        collectionPath: ref.path,
      );
    });

    final removedStream = ref.onChildRemoved.map((event) {
      final id = event.snapshot.key;
      _categoriesCache.removeWhere((c) => c['id'] == id);
      return FirebaseChangeDto(
        type: FirebaseChangeType.childremoved,
        key: '',
        data: {'categorias': List<Map<String, dynamic>>.from(_categoriesCache)},
        collectionPath: ref.path,
      );
    });

    return Rx.merge([addedStream, changedStream, removedStream]);
  }

  // ⭐ --- FUNCIÓN HELPER SOLO PARA PEDIDOS ---
  /// Limpia los datos de UN pedido (modifiers) y se asegura de que sea un Map
  Map<String, dynamic>? _cleanPedidoData(String id, dynamic value) {
    if (value is! Map) return null;

    final dataMap = Map<String, dynamic>.from(
      value.map((k, v) => MapEntry(k.toString(), v)),
    );

    // Inyecta el ID
    dataMap['id'] = id;

    if (dataMap['modifiers'] is List) {
      dataMap['modifiers'] = (dataMap['modifiers'] as List)
          .map((item) {
            if (item is Map) {
              return item.map((k, v) => MapEntry(k.toString(), v));
            }
            return null;
          })
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return dataMap;
  }

  // ⭐ --- FUNCIÓN DE STREAM DE PEDIDOS (REESCRITA) ---
  Stream<FirebaseChangeDto> _createOrdersStream(String path) {
    // Escucha en el nodo del Bar (ej. 'gestion_pedidos/Lacondesa')
    final ref = _database.ref('$path/$_idBar');
    _ordersCacheByMesa.clear();


    // Helper para emitir la lista aplanada
    Stream<FirebaseChangeDto> _emitFlattenedCache(
      FirebaseChangeType type,
      String collectionPath,
    ) {
      // Aplana el mapa de [Mesa -> Lista de Pedidos] en una sola [Lista de Pedidos]
      final flatList = _ordersCacheByMesa.values
          .expand((listaDePedidos) => listaDePedidos)
          .toList();

      return Stream.value(
        FirebaseChangeDto(
          type: type,
          key: '',
          // Envía la lista aplanada bajo la clave 'pedidos'
          data: {'pedidos': flatList},
          collectionPath: collectionPath,
        ),
      );
    }

    // onChildAdded -> Se añade una Mesa
    final addedStream = ref.onChildAdded.asyncExpand((event) {
      final mesaId = event.snapshot.key ?? 'unknown';
      final Map<String, dynamic> pedidosDeLaMesa = Map<String, dynamic>.from(
        (event.snapshot.value as Map).map((k, v) => MapEntry(k.toString(), v)),
      );

      final List<Map<String, dynamic>> cleanedOrders = [];
      pedidosDeLaMesa.forEach((pedidoId, pedidoData) {
        final cleaned = _cleanPedidoData(pedidoId, pedidoData);
        if (cleaned != null) {
          cleanedOrders.add(cleaned);
        }
      });

      _ordersCacheByMesa[mesaId] = cleanedOrders;
      return _emitFlattenedCache(FirebaseChangeType.childadded, ref.path);
    });

    // onChildChanged -> Se actualiza una Mesa (se añade/modifica un pedido)
    final changedStream = ref.onChildChanged.asyncExpand((event) {
      final mesaId = event.snapshot.key ?? 'unknown';
      final Map<String, dynamic> pedidosDeLaMesa = Map<String, dynamic>.from(
        (event.snapshot.value as Map).map((k, v) => MapEntry(k.toString(), v)),
      );

      final List<Map<String, dynamic>> cleanedOrders = [];
      pedidosDeLaMesa.forEach((pedidoId, pedidoData) {
        final cleaned = _cleanPedidoData(pedidoId, pedidoData);
        if (cleaned != null) {
          cleanedOrders.add(cleaned);
        }
      });

      _ordersCacheByMesa[mesaId] = cleanedOrders;
      return _emitFlattenedCache(FirebaseChangeType.childchanged, ref.path);
    });

    // onChildRemoved -> Se borra una Mesa
    final removedStream = ref.onChildRemoved.asyncExpand((event) {
      final mesaId = event.snapshot.key ?? 'unknown';
      _ordersCacheByMesa.remove(mesaId);
      return _emitFlattenedCache(FirebaseChangeType.childremoved, ref.path);
    });

    return Rx.merge([addedStream, changedStream, removedStream]);
  }

  // --- IMPLEMENTACIÓN DE STREAMS DE LECTURA (PUERTOS DEL CONTRATO) ---

  @override
  Stream<FirebaseChangeDto> get rawProductsStream =>
      _createChangeStream('productos');

  @override
  Stream<FirebaseChangeDto> get rawCategoriesStream =>
      _createCategoriesStream('ficha_local');

  @override
  Stream<FirebaseChangeDto> get rawOrdersStream =>
      _createOrdersStream('gestion_pedidos');

  @override
  Stream<FirebaseChangeDto> get rawTablesStream =>
      _createChangeStream('gestion_local');

  // --- IMPLEMENTACIÓN DE COMANDOS Y CONTROL ---

  @override
  Future<Result<void>> initializeListeners() async {
    // Solo valida que el idBar existe.
    try {
      final _ = _idBar;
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
  Future<Result<void>> updateEstadoPedido({
    required String mesa,
    required String idPedido,
    required String nuevoEstado,
  }) async {
    try {
      final ref = _database.ref('gestion_pedidos/$_idBar/$mesa/$idPedido');
      await ref.update({'estado_linea': nuevoEstado});
      return const Result.success(null);
    } catch (error) {
      return Result.failure(
        error: RepositoryError.fromDataSourceError(
          NetworkError.fromException(error),
        ),
      );
    }
  }

  @override
  Future<void> dispose() async {
    // La cancelación la gestiona el suscriptor (ListenerRepositoryImpl)
  }
}
