// data/data_sources/remote/streams/orders_firebase_stream.dart

import 'package:firebase_database/firebase_database.dart';
import 'package:qribar_cocina/data/data_sources/remote/mappers/order_firebase_mapper.dart';
import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart';
import 'package:rxdart/rxdart.dart';

/// 🔄 Factory especializada para streams de pedidos.
///
/// Responsabilidad ÚNICA (SRP): Crear streams de pedidos con caché por mesa.
///
/// Los pedidos tienen una estructura diferente (Mesa -> Pedidos),
/// por eso necesitan su propia implementación.
final class OrdersFirebaseStreamFactory {
  const OrdersFirebaseStreamFactory({required OrderFirebaseMapper mapper})
    : _mapper = mapper;

  final OrderFirebaseMapper _mapper;

  /// Crea un stream de pedidos que cachea por mesa.
  Stream<FirebaseChangeDto> createStream({required DatabaseReference ref}) {
    // Caché por mesa: {mesaId: [pedido1, pedido2, ...]}
    final Map<String, List<Map<String, dynamic>>> cacheByMesa = {};

    // Helper para emitir la lista aplanada
    FirebaseChangeDto emitFlattenedCache(FirebaseChangeType type) {
      final flatList = cacheByMesa.values.expand((pedidos) => pedidos).toList();

      return FirebaseChangeDto(
        type: type,
        key: '',
        data: {'pedidos': flatList},
        collectionPath: ref.path,
      );
    }

    // onChildAdded -> Se añade una Mesa
    final addedStream = ref.onChildAdded.map((event) {
      final mesaId = event.snapshot.key ?? 'unknown';
      final rawData = event.snapshot.value;

      if (rawData is Map) {
        cacheByMesa[mesaId] = _mapper.extractPedidosFromMesa(rawData);
      }

      return emitFlattenedCache(FirebaseChangeType.childadded);
    });

    // onChildChanged -> Se actualiza una Mesa
    final changedStream = ref.onChildChanged.map((event) {
      final mesaId = event.snapshot.key ?? 'unknown';
      final rawData = event.snapshot.value;

      if (rawData is Map) {
        cacheByMesa[mesaId] = _mapper.extractPedidosFromMesa(rawData);
      }

      return emitFlattenedCache(FirebaseChangeType.childchanged);
    });

    // onChildRemoved -> Se borra una Mesa
    final removedStream = ref.onChildRemoved.map((event) {
      final mesaId = event.snapshot.key ?? 'unknown';
      cacheByMesa.remove(mesaId);

      return emitFlattenedCache(FirebaseChangeType.childremoved);
    });

    return Rx.merge([addedStream, changedStream, removedStream]);
  }
}
