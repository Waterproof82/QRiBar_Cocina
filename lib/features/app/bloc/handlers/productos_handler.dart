// features/app/bloc/handlers/productos_handler.dart

import 'dart:developer';

import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/domain_event_handler.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';

/// 🛡️ SRP: Handler dedicado EXCLUSIVAMENTE a procesar productos.
///
/// Implementa [DomainDataHandler<Product>] siguiendo ISP.
final class ProductosHandler implements DomainDataHandler<Product> {
  const ProductosHandler();

  @override
  DataListenerState? handle(
    List<Product> incomingProducts,
    DataListenerState currentState,
  ) {
    // 1. Convertir lista actual a Mapa para búsqueda O(1)
    final Map<String, Product> productMap = {
      for (final p in currentState.productos) p.id: p,
    };

    // 2. Upsert (Actualizar o Insertar) con la lista entrante
    for (final p in incomingProducts) {
      productMap[p.id] = p;
    }

    log(
      '📦 [ProductosHandler] Productos actualizados. Total: ${productMap.length}',
    );

    return currentState.copyWith(
      productos: List.unmodifiable(productMap.values),
    );
  }
}
