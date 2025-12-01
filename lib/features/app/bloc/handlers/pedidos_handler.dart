// features/app/bloc/handlers/pedidos_handler.dart

import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/use_cases/filter_pedidos_for_cocina_use_case.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/domain_event_handler.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';

/// 🛡️ SRP: Handler dedicado EXCLUSIVAMENTE a procesar pedidos.
///
/// Implementa [DomainDataHandler<Pedido>] siguiendo ISP.
/// Depende de [FilterPedidosForCocinaUseCase] (DIP - abstracción).
final class PedidosHandler implements DomainDataHandler<Pedido> {
  final FilterPedidosForCocinaUseCase _filterUseCase;

  const PedidosHandler({required FilterPedidosForCocinaUseCase filterUseCase})
    : _filterUseCase = filterUseCase;

  @override
  DataListenerState? handle(
    List<Pedido> incomingPedidos,
    DataListenerState currentState,
  ) {
    // 1. Filtrar usando el UseCase (Single Source of Truth)
    final pedidosFiltrados = _filterUseCase.execute(incomingPedidos);

    // 2. Reemplazo total: los pedidos que no estén en la lista desaparecen
    return currentState.copyWith(pedidos: List.unmodifiable(pedidosFiltrados));
  }
}
