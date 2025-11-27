import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/ports/pedido_command_port.dart';
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case.dart';

final class UpdateEnMarchaPedidoUseCaseImpl
    implements UpdateEnMarchaPedidoUseCase {
  final PedidoCommandPort _pedidoCommandPort;

  UpdateEnMarchaPedidoUseCaseImpl({required PedidoCommandPort commandPort})
    : _pedidoCommandPort = commandPort;

  @override
  Future<Result<void>> execute({
    required String idPedido,
    required String idMesa,
    required bool enMarcha,
  }) async {
    return _pedidoCommandPort.updateEnMarchaPedido(
      idPedido: idPedido,
      idMesa: idMesa,
      enMarcha: enMarcha,
    );
  }
}
