// data/data_sources/remote/contracts/order_commands_contract.dart

import 'package:qribar_cocina/app/types/result.dart';

/// ✏️ Contrato para operaciones de escritura sobre pedidos.
///
/// Úsalo cuando necesites modificar el estado de pedidos.
/// Separado de lectura para cumplir CQRS (Command Query Responsibility Segregation).
abstract interface class OrderCommandsContract {
  /// Actualiza el estado de un pedido específico.
  ///
  /// [mesa] - Identificador de la mesa
  /// [idPedido] - Identificador único del pedido
  /// [nuevoEstado] - Nuevo estado a establecer
  Future<Result<void>> updateEstadoPedido({
    required String mesa,
    required String idPedido,
    required String nuevoEstado,
  });

  /// Actualiza el flag "en marcha" de un pedido.
  ///
  /// [mesa] - Identificador de la mesa
  /// [idPedido] - Identificador único del pedido
  /// [enMarcha] - Si el pedido está en preparación
  Future<Result<void>> updateEnMarchaPedido({
    required String mesa,
    required String idPedido,
    required bool enMarcha,
  });
}
