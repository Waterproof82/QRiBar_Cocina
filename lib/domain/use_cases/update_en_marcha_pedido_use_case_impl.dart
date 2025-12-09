import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/repositories/pedido_command_repository.dart';
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case.dart';

final class UpdateEnMarchaPedidoUseCaseImpl
    implements UpdateEnMarchaPedidoUseCase {
  final PedidoCommandRepository _pedidoCommandRepository;

  UpdateEnMarchaPedidoUseCaseImpl({
    required PedidoCommandRepository commandRepository,
  }) : _pedidoCommandRepository = commandRepository;

  @override
  Future<Result<void>> execute({
    required String idPedido,
    required String idMesa,
    required bool enMarcha,
  }) async {
    return _pedidoCommandRepository.updateEnMarchaPedido(
      idPedido: idPedido,
      idMesa: idMesa,
      enMarcha: enMarcha,
    );
  }
}
