// data/mappers/helpers/linea_pedido_builder.dart

import 'package:qribar_cocina/data/dtos/pedido/pedido_dto.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/linea_pedido/linea_pedido.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';

/// 🏗️ Constructor de LineaPedido desde DTOs.
///
/// Responsabilidad ÚNICA (SRP): Construir una entidad LineaPedido
/// a partir de un DTO, producto y categoría resueltos.
final class LineaPedidoBuilder {
  const LineaPedidoBuilder();

  /// Construye una LineaPedido enriquecida con datos del producto y categoría.
  ///
  /// - [dto]: DTO crudo del pedido
  /// - [product]: Producto resuelto (puede ser null)
  /// - [category]: Categoría resuelta (puede ser null)
  LineaPedido build({
    required PedidoDto dto,
    Product? product,
    CategoriaProducto? category,
  }) {
    // Calcular envío desde categoría
    final String envioCalculado = category?.envio ?? 'barra';

    // Calcular nombre considerando ración
    final String nombreReal = _calculateNombre(dto, product);

    // Calcular precio
    final double precioReal = _calculatePrecio(dto, product);

    return LineaPedido(
      id: dto.id,
      productoId: dto.idProducto,
      nombreProducto: nombreReal,
      cantidad: dto.cantidad,
      precioUnitario: precioReal,
      estado: dto.estadoLinea,
      nota: dto.nota,
      modifiers: dto.modifiers?.map((m) => m.toDomain()).toList() ?? [],
      envio: envioCalculado,
      enMarcha: dto.enMarcha,
      esRacion: dto.racion ?? true,
    );
  }

  /// Calcula el nombre del producto considerando si es media ración.
  ///
  /// - esRacion = true → Ración COMPLETA → nombre normal
  /// - esRacion = false → MEDIA ración → nombreRacionMedia
  String _calculateNombre(PedidoDto dto, Product? product) {
    // Prioridad 1: Título explícito en el DTO
    if (dto.titulo != null && dto.titulo!.isNotEmpty) {
      return dto.titulo!;
    }

    // Prioridad 2: Nombre del producto
    if (product != null) {
      final bool esRacion = dto.racion ?? true;
      if (esRacion) {
        return product.nombre;
      } else {
        // Media ración
        final sufijo = product.nombreRacionMedia ?? 'Media Ración';
        return '${product.nombre} ($sufijo)';
      }
    }

    // Fallback
    return '?';
  }

  /// Calcula el precio del producto.
  double _calculatePrecio(PedidoDto dto, Product? product) {
    if (dto.precioProducto != null && dto.precioProducto! > 0) {
      return dto.precioProducto!;
    }
    return product?.precio ?? 0.0;
  }
}
