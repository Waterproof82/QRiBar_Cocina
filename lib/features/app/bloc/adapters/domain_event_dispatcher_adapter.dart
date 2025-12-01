// features/app/bloc/adapters/domain_event_dispatcher_adapter.dart

import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/domain_event_handler.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';
import 'package:qribar_cocina/features/app/bloc/ports/domain_event_dispatcher_port.dart';

/// 🔋 ADAPTER: Implementación concreta de [DomainEventDispatcherPort].
///
/// Despacha Domain Events a sus handlers especializados.
/// Centraliza la lógica de routing de eventos (Open/Closed Principle).
/// Depende de abstracciones [DomainDataHandler] (DIP).
final class DomainEventDispatcherAdapter implements DomainEventDispatcherPort {
  final DomainDataHandler<Product> _productosHandler;
  final DomainDataHandler<CategoriaProducto> _categoriasHandler;
  final DomainDataHandler<Pedido> _pedidosHandler;

  const DomainEventDispatcherAdapter({
    required DomainDataHandler<Product> productosHandler,
    required DomainDataHandler<CategoriaProducto> categoriasHandler,
    required DomainDataHandler<Pedido> pedidosHandler,
  }) : _productosHandler = productosHandler,
       _categoriasHandler = categoriasHandler,
       _pedidosHandler = pedidosHandler;

  @override
  DataListenerState? dispatch(DomainEvent event, ListenerState currentState) {
    if (currentState is! DataListenerState) return null;

    return switch (event) {
      final ProductosRecibidos e => _productosHandler.handle(
        e.productos,
        currentState,
      ),
      final CategoriasRecibidas e => _categoriasHandler.handle(
        e.categorias,
        currentState,
      ),
      final PedidosActualizados e => _pedidosHandler.handle(
        e.pedidos,
        currentState,
      ),
      _ => currentState, // Caso por defecto para extensibilidad
    };
  }
}
