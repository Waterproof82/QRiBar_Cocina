// data/mappers/domain_event_mapper.dart
//
// ✅ REFACTORIZADO: Cumple SRP, DIP, ISP y Clean Architecture
// - Interfaces segregadas por tipo de entidad
// - Helpers extraídos a clases separadas
// - Sin lógica duplicada

import 'package:qribar_cocina/data/dtos/categoria_producto/categoria_producto_dto.dart';
import 'package:qribar_cocina/data/dtos/pedido/pedido_dto.dart';
import 'package:qribar_cocina/data/dtos/product/product_dto.dart';
import 'package:qribar_cocina/data/mappers/helpers/helpers.dart';
import 'package:qribar_cocina/data/mappers/interfaces/interfaces.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';

// =============================================================================
// CONTRATO COMPUESTO (Para retrocompatibilidad)
// =============================================================================

/// Contrato compuesto que agrupa todos los mappers de eventos.
///
/// Implementa ISP: cada mapper individual puede usarse por separado.
abstract interface class DomainEventMapper
    implements ProductEventMapper, CategoryEventMapper, OrderEventMapper {}

// =============================================================================
// IMPLEMENTACIÓN
// =============================================================================

/// 🎯 Implementación del mapper de eventos de dominio.
///
/// Responsabilidad ÚNICA (SRP): Orquestar la transformación de datos
/// crudos a eventos de dominio, delegando a helpers especializados.
///
/// Principios aplicados:
/// - SRP: Delega lógica compleja a helpers
/// - DIP: Depende de abstracciones (helpers inyectables)
/// - ISP: Implementa interfaces segregadas
final class DomainEventMapperImpl implements DomainEventMapper {
  DomainEventMapperImpl({SafeParser? parser, LineaPedidoBuilder? lineaBuilder})
    : _parser = parser ?? const SafeParser(),
      _lineaBuilder = lineaBuilder ?? const LineaPedidoBuilder();

  final SafeParser _parser;
  final LineaPedidoBuilder _lineaBuilder;

  // ===========================================================================
  // PRODUCTOS
  // ===========================================================================

  @override
  DomainEvent mapProducts(Map<String, dynamic> rawMap) {
    final values = rawMap.containsKey('nombre_producto')
        ? [rawMap]
        : rawMap.values;

    final dtos = _parser.parse<ProductDto>(
      rawValues: values,
      fromJson: ProductDto.fromJson,
    );

    return ProductosRecibidos(
      productos: dtos.map((d) => d.toDomain()).toList(),
    );
  }

  // ===========================================================================
  // CATEGORÍAS
  // ===========================================================================

  @override
  DomainEvent mapCategories(Map<String, dynamic> rawMap) {
    final dtos = _parser.parse<CategoriaProductoDto>(
      rawValues: rawMap.values,
      fromJson: CategoriaProductoDto.fromJson,
    );

    return CategoriasRecibidas(
      categorias: dtos.map((d) => d.toDomain()).toList(),
    );
  }

  // ===========================================================================
  // PEDIDOS
  // ===========================================================================

  @override
  DomainEvent mapOrders(
    Map<String, dynamic> rawMap, {
    required Map<String, Product> productCache,
    required Map<String, CategoriaProducto> categoryCache,
  }) {
    // 1. Crear resolver de categorías
    final categoryResolver = CategoryResolver(categoryCache: categoryCache);

    // 2. Parsear DTOs con limpieza de modifiers
    final dtos = _parser.parse<PedidoDto>(
      rawValues: rawMap.values,
      fromJson: PedidoDto.fromJson,
      customCleaner: _cleanModifiers,
    );

    // 3. Agrupar por pedido
    final groupedDtos = _groupByPedido(dtos);

    // 4. Mapear a entidades de dominio
    final domainPedidos = groupedDtos.entries
        .map(
          (entry) => _buildPedido(
            entry: entry,
            productCache: productCache,
            categoryResolver: categoryResolver,
          ),
        )
        .whereType<Pedido>()
        .toList();

    return PedidosActualizados(pedidos: domainPedidos);
  }

  /// Limpia los modifiers convirtiendo Map a List si es necesario.
  Map<String, dynamic> _cleanModifiers(Map<String, dynamic> data) {
    if (data['modifiers'] is Map) {
      data['modifiers'] = (data['modifiers'] as Map).values.toList();
    }
    data['modifiers'] ??= [];
    return data;
  }

  /// Agrupa DTOs por numPedido-mesa.
  Map<String, List<PedidoDto>> _groupByPedido(Iterable<PedidoDto> dtos) {
    final Map<String, List<PedidoDto>> grouped = {};
    for (final dto in dtos) {
      final String groupKey = '${dto.numPedido}-${dto.mesa}';
      grouped.putIfAbsent(groupKey, () => []).add(dto);
    }
    return grouped;
  }

  /// Construye un Pedido de dominio desde un grupo de DTOs.
  Pedido? _buildPedido({
    required MapEntry<String, List<PedidoDto>> entry,
    required Map<String, Product> productCache,
    required CategoryResolver categoryResolver,
  }) {
    final lineDtos = entry.value;
    if (lineDtos.isEmpty) return null;

    final metadata = lineDtos.first;

    final lineas = lineDtos.map((dto) {
      final product = productCache[dto.idProducto.toString()];
      final category = categoryResolver.resolve(product);

      return _lineaBuilder.build(
        dto: dto,
        product: product,
        category: category,
      );
    }).toList();

    return Pedido(
      id: entry.key,
      numPedido: metadata.numPedido,
      mesa: metadata.mesa,
      fechaHora: metadata.extractFechaHora(),
      lineas: lineas,
    );
  }
}
