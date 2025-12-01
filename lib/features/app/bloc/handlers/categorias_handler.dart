// features/app/bloc/handlers/categorias_handler.dart

import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/domain_event_handler.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';

/// 🛡️ SRP: Handler dedicado EXCLUSIVAMENTE a procesar categorías.
///
/// Implementa [DomainDataHandler<CategoriaProducto>] siguiendo ISP.
final class CategoriasHandler implements DomainDataHandler<CategoriaProducto> {
  const CategoriasHandler();

  @override
  DataListenerState? handle(
    List<CategoriaProducto> incomingCategories,
    DataListenerState currentState,
  ) {
    // Las categorías suelen ser maestros estáticos, pero usamos Merge por consistencia.
    final Map<String, CategoriaProducto> catMap = {
      for (final c in currentState.categorias) c.id: c,
    };

    for (final c in incomingCategories) {
      catMap[c.id] = c;
    }

    return currentState.copyWith(categorias: List.unmodifiable(catMap.values));
  }
}
