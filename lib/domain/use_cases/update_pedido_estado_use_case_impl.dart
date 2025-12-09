import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/repositories/pedido_command_repository.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case.dart';
import 'package:qribar_cocina/domain/value_objects/estado_pedido/estado_pedido.dart';

// ⭐ Implements the Contract.
final class UpdatePedidoEstadoUseCaseImpl implements UpdatePedidoEstadoUseCase {
  final PedidoCommandRepository _pedidoCommandRepository;

  UpdatePedidoEstadoUseCaseImpl({
    required PedidoCommandRepository commandRepository,
  }) : _pedidoCommandRepository = commandRepository;

  @override
  Future<Result<void>> execute({
    required String idPedido,
    required String idMesa, // ✅ 1. Receive data from UI
    required String nuevoEstadoRaw,
  }) async {
    try {
      // Domain validation and conversion (String -> Value Object)
      final nuevoEstadoVO = EstadoPedido.fromString(nuevoEstadoRaw);

      // 2. Pass all data to Repository (Infrastructure)
      return _pedidoCommandRepository.updateEstadoPedido(
        idPedido: idPedido,
        idMesa: idMesa, // ✅ 2. Inject real table (goodbye mesa_desconocida)
        nuevoEstado: nuevoEstadoVO,
      );
    } on ArgumentError catch (e) {
      // 3. Domain validation error handling.
      return Result.failure(
        error: RepositoryError.badRequestListErrors([
          e.message?.toString() ?? 'Invalid argument',
        ]),
      );
    }
  }
}
