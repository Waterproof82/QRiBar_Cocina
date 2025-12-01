// data/data_sources/remote/contracts/dynamic_data_streams_contract.dart

import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart';

/// 📖 Contrato para streams de datos dinámicos (pedidos y mesas).
///
/// Estos datos cambian frecuentemente en tiempo real.
/// Úsalo cuando necesites datos que se actualizan constantemente.
abstract interface class DynamicDataStreamsContract {
  /// Stream unificado de pedidos.
  /// El payload incluye la 'mesaId' para identificar el origen.
  Stream<FirebaseChangeDto> get rawOrdersStream;

  /// Stream de cambios en salas/mesas.
  Stream<FirebaseChangeDto> get rawTablesStream;
}
