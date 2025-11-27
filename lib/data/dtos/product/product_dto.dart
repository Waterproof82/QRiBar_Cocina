import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/data/dtos/complemento/complemento_dto.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/value_objects/alergeno/alergeno.dart';
import 'package:qribar_cocina/domain/value_objects/complemento/complemento.dart';
import 'package:qribar_cocina/domain/value_objects/modifier/modifier.dart';

part 'product_dto.freezed.dart';
part 'product_dto.g.dart';

@freezed
sealed class ProductDto with _$ProductDto {
  const ProductDto._();

  const factory ProductDto({
    String? id,
    @JsonKey(name: 'categoria_producto') String? categoriaProducto,

    // 🛡️ BLINDAJE: dynamic para IDs
    @JsonKey(name: 'categoria_id') dynamic categoriaIdRaw,

    @JsonKey(name: 'coste_producto') double? costeProducto,
    @JsonKey(name: 'descripcion_producto') String? descripcionProducto,
    @JsonKey(name: 'foto_url') String? fotoUrl,
    @JsonKey(name: 'nombre_producto') String? nombreProducto,

    // 🛡️ BLINDAJE: num? acepta int y double
    @JsonKey(name: 'precio_producto') num? precioProducto,
    @JsonKey(name: 'orden') num? orden,
    @JsonKey(name: 'disponible') bool? disponible,

    @JsonKey(name: 'nombre_racion') String? nombreRacion,
    @JsonKey(name: 'nombre_racion_media') String? nombreRacionMedia,

    // 🚨 BLINDAJE TOTAL: Usamos dynamic para aceptar Listas ([]) o Mapas ({})
    // Firebase decide arbitrariamente qué enviar, así que aceptamos ambos.
    @JsonKey(name: 'alergogenos') dynamic alergogenos,
    @JsonKey(name: 'complementos') dynamic complementos,
    @JsonKey(name: 'modifiers') dynamic modifiers,
  }) = _ProductDto;

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);

  Product toDomain() {
    // =========================================================================
    // 1. COMPLEMENTOS (Maneja tanto Map como List)
    // =========================================================================
    List<Complemento> domainComplementos = [];

    if (complementos is Map) {
      domainComplementos = (complementos as Map).entries.map((entry) {
        final idKey = entry.key.toString();
        final data = entry.value;
        final mapData = (data is Map)
            ? Map<String, dynamic>.from(data)
            : <String, dynamic>{};

        var dto = ComplementoDto.fromJson(mapData);
        if (dto.id == null || dto.id!.isEmpty) dto = dto.copyWith(id: idKey);

        return dto.toDomain();
      }).toList();
    } else if (complementos is List) {
      // Caso raro donde Firebase convierte a lista
      domainComplementos = (complementos as List)
          .map((item) {
            if (item is Map) {
              return ComplementoDto.fromJson(
                Map<String, dynamic>.from(item),
              ).toDomain();
            }
            return null;
          })
          .whereType<Complemento>()
          .toList();
    }

    // =========================================================================
    // 2. MODIFICADORES (Maneja tanto Map como List)
    // =========================================================================
    List<Modifier> domainModifiers = [];

    if (modifiers is Map) {
      domainModifiers = (modifiers as Map).entries
          .where(
            (entry) => entry.key.toString().isNotEmpty && entry.value is num,
          )
          .map((entry) {
            return Modifier(
              name: entry.key.toString(),
              increment: (entry.value as num).toDouble(),
              mainProductId: id ?? 'UNKNOWN',
            );
          })
          .toList();
    } else if (modifiers is List) {
      // Caso array: [{"name": "Queso", "increment": 1.5}] (si ocurriera)
      // O si Firebase envía lista vacía []
      // Simplemente lo ignoramos o parseamos si es objeto complejo
    }

    // =========================================================================
    // 3. ALÉRGENOS (Maneja tanto Map como List)
    // =========================================================================
    List<Alergeno> domainAlergenos = [];

    if (alergogenos is Map) {
      // Formato: {"Gluten": true}
      domainAlergenos = (alergogenos as Map).entries
          .where((entry) => entry.value == true)
          .map((entry) => Alergeno(nombre: entry.key.toString()))
          .toList();
    } else if (alergogenos is List) {
      // Formato: ["Gluten", "Lactosa"]
      domainAlergenos = (alergogenos as List)
          .map((e) => Alergeno(nombre: e.toString()))
          .toList();
    }

    // =========================================================================
    // 4. RESOLUCIÓN DE IDs Y PRECIOS
    // =========================================================================
    final String catId = categoriaProducto ?? categoriaIdRaw?.toString() ?? '';

    return Product(
      id: id ?? '',
      categoriaId: catId,
      nombre: nombreProducto ?? 'Sin Nombre',
      descripcion: descripcionProducto,
      precio: precioProducto?.toDouble() ?? 0.0,
      disponible: disponible ?? false,
      orden: orden?.toInt() ?? 0,
      fotoUrl: fotoUrl,
      nombreRacion: nombreRacion,
      nombreRacionMedia: nombreRacionMedia,
      alergenos: domainAlergenos,
      complementos: domainComplementos,
      modifiers: domainModifiers,
    );
  }
}
