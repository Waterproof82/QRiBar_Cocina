import 'package:qribar_cocina/app/enums/estado_pedido_enum.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';

abstract interface class FilterPedidosForCocinaUseCase {
  List<Pedido> execute(List<Pedido> todosLosPedidos);
}

final class FilterPedidosForCocinaUseCaseImpl
    implements FilterPedidosForCocinaUseCase {
  @override
  List<Pedido> execute(List<Pedido> todosLosPedidos) {
    // 1. Filtramos los Pedidos que tengan algo que ver con cocina
    final pedidosRelevantes = todosLosPedidos.where((pedido) {
      // Verificamos el flag maestro (calculado en el Mapper)
      // O verificamos las líneas directamente para seguridad doble
      return pedido.lineas.any(
        (linea) =>
            linea.envio.toLowerCase() == 'cocina' &&
            linea.estado != EstadoPedidoEnum.bloqueado.name,
      );
    }).toList();

    // 2. (OPCIONAL) Limpiar las líneas dentro del pedido
    // Si quieres que en la tablet de cocina NO aparezcan las Coca-Colas,
    // debes crear una copia del pedido filtrando sus líneas.
    return pedidosRelevantes.map((pedido) {
      final lineasSoloCocina = pedido.lineas
          .where((linea) => linea.envio.toLowerCase() == 'cocina')
          .toList();

      // copyWith viene de Freezed
      return pedido.copyWith(lineas: lineasSoloCocina);
    }).toList();
  }
}
