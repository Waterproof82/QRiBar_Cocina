// domain/repositories/pedido_command_repository.dart

import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/value_objects/estado_pedido/estado_pedido.dart';

/// Repository contract for persistence commands of the Pedido aggregate.
///
/// Used by Use Cases to modify the state of Pedido.
abstract interface class PedidoCommandRepository {
  Future<Result<void>> updateEstadoPedido({
    required String idPedido,
    required String idMesa,
    required EstadoPedido nuevoEstado, // Use of Value Object (DDD)
  });

  Future<Result<void>> updateEnMarchaPedido({
    required String idPedido,
    required String idMesa,
    required bool enMarcha,
  });
}
