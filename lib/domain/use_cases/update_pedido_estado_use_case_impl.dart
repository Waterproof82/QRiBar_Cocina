import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/ports/pedido_command_port.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case.dart';
import 'package:qribar_cocina/domain/value_objects/estado_pedido/estado_pedido.dart';

// ⭐ Implementa el Contrato.
final class UpdatePedidoEstadoUseCaseImpl implements UpdatePedidoEstadoUseCase {
  final PedidoCommandPort _pedidoCommandPort;

  UpdatePedidoEstadoUseCaseImpl({required PedidoCommandPort commandPort})
    : _pedidoCommandPort = commandPort;

  @override
  Future<Result<void>> execute({
    required String idPedido,
    required String idMesa, // ✅ 1. Recibimos el dato de la UI
    required String nuevoEstadoRaw,
  }) async {
    try {
      // Validación y conversión de Dominio (String -> Value Object)
      final nuevoEstadoVO = EstadoPedido.fromString(nuevoEstadoRaw);

      // 2. Pasamos todos los datos al Puerto (Infraestructura)
      return _pedidoCommandPort.updateEstadoPedido(
        idPedido: idPedido,
        idMesa: idMesa, // ✅ 2. Inyectamos la mesa real (adiós mesa_desconocida)
        nuevoEstado: nuevoEstadoVO,
      );
    } on ArgumentError catch (e) {
      // 3. Manejo de error de validación de Dominio.
      return Result.failure(
        error: RepositoryError.fromDataSourceError(e.message),
      );
    }
  }
}
