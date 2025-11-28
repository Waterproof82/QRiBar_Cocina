import 'package:qribar_cocina/app/types/result.dart';

/// 🛡️ Contrato de Dominio para actualizar el estado "en marcha" de un Pedido.
abstract interface class UpdateEnMarchaPedidoUseCase {
  Future<Result<void>> execute({
    required String idPedido,
    required String idMesa,
    required bool enMarcha,
  });
}
