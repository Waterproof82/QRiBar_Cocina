// data/data_sources/remote/interfaces/order_commands.dart

import 'package:qribar_cocina/app/types/result.dart';

/// ✏️ Interface for write operations on orders (CQRS - Command).
///
/// Use when you need to modify order state.
/// Separated from reading to comply with CQRS (Command Query Responsibility Segregation).
abstract interface class OrderCommands {
  /// Updates the state of a specific order.
  ///
  /// [mesa] - Table identifier
  /// [idPedido] - Unique order identifier
  /// [nuevoEstado] - New state to set
  Future<Result<void>> updateEstadoPedido({
    required String mesa,
    required String idPedido,
    required String nuevoEstado,
  });

  /// Updates the "in progress" flag of an order.
  ///
  /// [mesa] - Table identifier
  /// [idPedido] - Unique order identifier
  /// [enMarcha] - Whether the order is in preparation
  Future<Result<void>> updateEnMarchaPedido({
    required String mesa,
    required String idPedido,
    required bool enMarcha,
  });
}
