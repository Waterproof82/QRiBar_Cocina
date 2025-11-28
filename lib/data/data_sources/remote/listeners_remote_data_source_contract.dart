// data/data_sources/remote/listeners_remote_data_source_contract.dart

import 'dart:async';

import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart'; // Importamos el DTO de cambio

// data/data_sources/remote/listeners_remote_data_source_contract.dart

abstract interface class ListenersRemoteDataSourceContract {
  // Streams de cambio detallado para colecciones estáticas:
  Stream<FirebaseChangeDto> get rawProductsStream;
  Stream<FirebaseChangeDto> get rawCategoriesStream;

  // ✅ CORRECCIÓN CLAVE: Stream UNIFICADO de pedidos.
  // El DataSource escucha la colección raíz 'gestion_pedidos/idBar'
  // y el payload de FirebaseChangeDto debe incluir la 'mesaId' si es necesario.
  Stream<FirebaseChangeDto> get rawOrdersStream;

  // Nuevo stream para Salas/Mesas
  Stream<FirebaseChangeDto> get rawTablesStream;

  Future<Result<void>> updateEstadoPedido({
    required String mesa,
    required String idPedido,
    required String nuevoEstado,
  });

  // Es la abstracción que permite al Repositorio pedir al DataSource que prepare su conexión.
  Future<Result<void>> initializeListeners();

  Future<void> dispose();
}
