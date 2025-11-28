import 'dart:developer';

import 'package:qribar_cocina/data/dtos/categoria_producto/categoria_producto_dto.dart';
import 'package:qribar_cocina/data/dtos/pedido/pedido_dto.dart';
import 'package:qribar_cocina/data/dtos/product/product_dto.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/linea_pedido/linea_pedido.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';

abstract interface class DomainEventMapper {
  DomainEvent mapProducts(Map<String, dynamic> rawMap);
  DomainEvent mapCategories(Map<String, dynamic> rawMap);
  DomainEvent mapOrders(
    Map<String, dynamic> rawMap, {
    required Map<String, Product> productCache,
    required Map<String, CategoriaProducto> categoryCache,
  });
}

final class DomainEventMapperImpl implements DomainEventMapper {
  /// 🧹 NORMALIZADOR AGRESIVO (La clave de la solución)
  /// Elimina espacios, tabulaciones, y convierte a minúsculas.
  /// Ej: "Desayuno " -> "desayuno"
  String _normalize(String input) {
    return input
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), '') // Quita cualquier tipo de espacio
        .replaceAll(
          RegExp(r'[^\w]'),
          '',
        ); // Quita caracteres no alfanuméricos (opcional)
  }

  Iterable<D> _safeParse<D>({
    required Iterable rawValues,
    required D Function(Map<String, dynamic> json) fromJson,
    Map<String, dynamic> Function(Map<String, dynamic> raw)? customCleaner,
  }) {
    return rawValues.where((e) => e is Map).map((e) {
      try {
        var data = Map<String, dynamic>.from(
          (e as Map).map((k, v) => MapEntry(k.toString(), v)),
        );
        if (customCleaner != null) data = customCleaner(data);
        return fromJson(data);
      } catch (e) {
        return null;
      }
    }).whereType<D>();
  }

  @override
  DomainEvent mapProducts(Map<String, dynamic> rawMap) {
    final values = rawMap.containsKey('nombre_producto')
        ? [rawMap]
        : rawMap.values;
    final dtos = _safeParse<ProductDto>(
      rawValues: values,
      fromJson: ProductDto.fromJson,
    );
    return ProductosRecibidos(
      productos: dtos.map((d) => d.toDomain()).toList(),
    );
  }

  @override
  DomainEvent mapCategories(Map<String, dynamic> rawMap) {
    final dtos = _safeParse<CategoriaProductoDto>(
      rawValues: rawMap.values,
      fromJson: CategoriaProductoDto.fromJson,
    );
    return CategoriasRecibidas(
      categorias: dtos.map((d) => d.toDomain()).toList(),
    );
  }

  @override
  DomainEvent mapOrders(
    Map<String, dynamic> rawMap, {
    required Map<String, Product> productCache,
    required Map<String, CategoriaProducto> categoryCache,
  }) {
    // 1. PREPARACIÓN DE ÍNDICES (Usando Normalización Agresiva)
    final Map<String, CategoriaProducto> categoryByNameMap = {};
    for (final cat in categoryCache.values) {
      // Guardamos "desayuno" -> Objeto
      categoryByNameMap[_normalize(cat.nombre)] = cat;
    }

    // 2. Parseo DTOs
    final dtos = _safeParse<PedidoDto>(
      rawValues: rawMap.values,
      fromJson: PedidoDto.fromJson,
      customCleaner: (data) {
        if (data['modifiers'] is Map)
          data['modifiers'] = (data['modifiers'] as Map).values.toList();
        data['modifiers'] ??= [];
        return data;
      },
    );

    // 3. Agrupación
    final Map<String, List<PedidoDto>> groupedDtos = {};
    for (final dto in dtos) {
      final String groupKey = '${dto.numPedido}-${dto.mesa}';
      groupedDtos.putIfAbsent(groupKey, () => []).add(dto);
    }

    // 4. CRUCE Y MAPEO
    final domainPedidos = groupedDtos.entries
        .map((entry) {
          final lineDtos = entry.value;
          if (lineDtos.isEmpty) return null;
          final metadata = lineDtos.first;

          final List<LineaPedido> lineas = lineDtos.map((dto) {
            final String productKey = dto.idProducto.toString();
            final product = productCache[productKey];

            CategoriaProducto? category;

            if (product != null) {
              final String linkKeyRaw = product.categoriaId.toString();
              final String linkKeyNorm = _normalize(linkKeyRaw);

              // INTENTO 1: ID exacto (Firebase ID)
              category = categoryCache[linkKeyRaw];

              // INTENTO 2: Nombre Normalizado ("desayuno" == "desayuno")
              if (category == null) {
                category = categoryByNameMap[linkKeyNorm];
              }

              // 🕵️‍♂️ LOG DE DEPURACIÓN FORENSE (Solo si falla)
              if (category == null) {
                log('❌ FALLO CRÍTICO para "${product.nombre}"');
                log(
                  '   Producto apunta a: "$linkKeyRaw" (Normalizado: "$linkKeyNorm")',
                );
                log(
                  '   Comparando contra ${categoryByNameMap.length} categorías:',
                );

                // Buscamos si hay algo parecido
                final posibleMatch = categoryByNameMap.keys.firstWhere(
                  (k) => k.contains(linkKeyNorm) || linkKeyNorm.contains(k),
                  orElse: () => 'NINGUNA',
                );
                log('   Coincidencia más cercana: $posibleMatch');
              }
            }

            // C. Calcular Envío
            final String envioCalculado = category?.envio ?? 'barra';

            // D. Calcular Nombre (considerando ración)
            // esRacion = true → Ración COMPLETA → nombre normal
            // esRacion = false → MEDIA ración → nombreRacionMedia
            final bool esRacion =
                dto.racion ?? true; // Default true = ración completa
            String nombreReal;
            if (dto.titulo != null && dto.titulo!.isNotEmpty) {
              nombreReal = dto.titulo!;
            } else if (product != null) {
              nombreReal = esRacion
                  ? product
                        .nombre // Ración completa → nombre normal
                  : '${product.nombre} (${product.nombreRacionMedia ?? 'Media Ración'})'; // Media → con sufijo
            } else {
              nombreReal = '?';
            }

            final double precioReal =
                (dto.precioProducto != null && dto.precioProducto! > 0)
                ? dto.precioProducto!
                : (product?.precio ?? 0.0);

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
              esRacion: esRacion,
            );
          }).toList();

          return Pedido(
            id: entry.key,
            numPedido: metadata.numPedido,
            mesa: metadata.mesa,
            fechaHora: metadata.extractFechaHora(),
            lineas: lineas,
          );
        })
        .whereType<Pedido>()
        .toList();

    return PedidosActualizados(pedidos: domainPedidos);
  }
}
