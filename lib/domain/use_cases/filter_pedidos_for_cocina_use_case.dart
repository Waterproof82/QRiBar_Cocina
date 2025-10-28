// lib/domain/use_cases/filter_pedidos_for_cocina_use_case.dart

import 'package:qribar_cocina/app/enums/estado_pedido_enum.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido_entity.dart';

/// Encapsula la lógica de negocio para filtrar pedidos destinados a la cocina.
abstract interface class FilterPedidosForCocinaUseCase {
  List<PedidoEntity> execute(List<PedidoEntity> todosLosPedidos);
}

final class FilterPedidosForCocinaUseCaseImpl
    implements FilterPedidosForCocinaUseCase {
  @override
  List<PedidoEntity> execute(List<PedidoEntity> todosLosPedidos) {
    // 🚨 Esta lógica de filtrado se mueve desde el widget 'CocinaGeneralScreen'
    return todosLosPedidos
        .where(
          (p) =>
              p.estadoLinea != EstadoPedidoEnum.bloqueado.name &&
              p.envio ==
                  'cocina', // Asumimos 'cocina' es un valor fijo de negocio
        )
        .toList(growable: false);
  }
}
