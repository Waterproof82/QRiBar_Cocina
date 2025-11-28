// lib/domain/events/domain_events.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';

part 'domain_events.freezed.dart';

abstract class DomainEvent {
  const DomainEvent();
}

@freezed
sealed class ProductosRecibidos extends DomainEvent with _$ProductosRecibidos {
  const ProductosRecibidos._();

  const factory ProductosRecibidos({required List<Product> productos}) =
      _ProductosRecibidos;
}

@freezed
sealed class PedidosActualizados extends DomainEvent
    with _$PedidosActualizados {
  const PedidosActualizados._();

  const factory PedidosActualizados({required List<Pedido> pedidos}) =
      _PedidosActualizados;
}

@freezed
sealed class CategoriasRecibidas extends DomainEvent
    with _$CategoriasRecibidas {
  const CategoriasRecibidas._();

  const factory CategoriasRecibidas({
    required List<CategoriaProducto> categorias,
  }) = _CategoriasRecibidas;
}
