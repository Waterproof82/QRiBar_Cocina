// domain/ports/pedido_command_port.dart

import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/value_objects/estado_pedido/estado_pedido.dart';

/// Puerto de abstracción para comandos de persistencia del agregado Pedido.
///
/// Usado por Casos de Uso para modificar el estado del Pedido.
abstract interface class PedidoCommandPort {
  Future<Result<void>> updateEstadoPedido({
    required String idPedido,
    required String idMesa,
    required EstadoPedido nuevoEstado, // Uso de Value Object (DDD)
  });

  Future<Result<void>> updateEnMarchaPedido({
    required String idPedido,
    required String idMesa,
    required bool enMarcha,
  });
}
