import 'package:qribar_cocina/app/types/result.dart';

/// 🛡️ Contrato de Dominio para cambiar el estado de un Pedido.
abstract interface class UpdatePedidoEstadoUseCase {
  Future<Result<void>> execute({
    required String idPedido,
    required String nuevoEstadoRaw,
    required String idMesa,
  });
}
