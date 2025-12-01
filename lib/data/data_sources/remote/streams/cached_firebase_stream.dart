// data/data_sources/remote/streams/cached_firebase_stream.dart

import 'package:firebase_database/firebase_database.dart';
import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart';
import 'package:rxdart/rxdart.dart';

/// 🔄 Configuración para crear un stream cacheado de Firebase.
final class CachedStreamConfig {
  const CachedStreamConfig({required this.dataKey, required this.mapper});

  /// Clave bajo la cual se emiten los datos (ej: 'productos', 'categorias')
  final String dataKey;

  /// Función que transforma un evento de Firebase a un Map limpio
  final Map<String, dynamic>? Function(DatabaseEvent event) mapper;
}

/// 🏭 Factory para crear streams de Firebase con caché.
///
/// Responsabilidad ÚNICA (SRP): Crear streams que mantienen una caché
/// y emiten la lista completa en cada cambio.
///
/// Patrón: Factory + Strategy (el mapper es la estrategia)
final class CachedFirebaseStreamFactory {
  /// Crea un stream que cachea items y emite la lista completa.
  ///
  /// - [ref]: Referencia de Firebase a escuchar
  /// - [config]: Configuración con el mapper y la clave de datos
  ///
  /// Retorna un Stream<FirebaseChangeDto> con la lista completa en cada emisión.
  Stream<FirebaseChangeDto> createStream({
    required DatabaseReference ref,
    required CachedStreamConfig config,
  }) {
    // Caché local para este stream
    final List<Map<String, dynamic>> cache = [];

    // Helper para emitir la lista completa
    FirebaseChangeDto emitFullList(FirebaseChangeType type) {
      return FirebaseChangeDto(
        type: type,
        key: '',
        data: {config.dataKey: List<Map<String, dynamic>>.from(cache)},
        collectionPath: ref.path,
      );
    }

    // Helper para actualizar caché
    void updateCache(Map<String, dynamic> dataMap) {
      final id = dataMap['id'];
      final idx = cache.indexWhere((item) => item['id'] == id);
      if (idx >= 0) {
        cache[idx] = dataMap;
      } else {
        cache.add(dataMap);
      }
    }

    // Stream de añadidos
    final addedStream = ref.onChildAdded.map((event) {
      final dataMap = config.mapper(event);
      if (dataMap != null) {
        updateCache(dataMap);
      }
      return emitFullList(FirebaseChangeType.childadded);
    });

    // Stream de modificados
    final changedStream = ref.onChildChanged.map((event) {
      final dataMap = config.mapper(event);
      if (dataMap != null) {
        updateCache(dataMap);
      }
      return emitFullList(FirebaseChangeType.childchanged);
    });

    // Stream de eliminados
    final removedStream = ref.onChildRemoved.map((event) {
      final id = event.snapshot.key;
      cache.removeWhere((item) => item['id'] == id);
      return emitFullList(FirebaseChangeType.childremoved);
    });

    return Rx.merge([addedStream, changedStream, removedStream]);
  }
}
