// lib/data/dtos/product/product_dto.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/data/dtos/complemento/complemento_dto.dart';
import 'package:qribar_cocina/data/dtos/modifier/modifier_dto.dart';

part 'product_dto.freezed.dart';
part 'product_dto.g.dart';

@freezed
sealed class ProductDto with _$ProductDto {
  const ProductDto._();

  const factory ProductDto({
    required String categoriaProducto,
    double? costeProducto,
    String? descripcionProducto,
    String? descripcionProductoEn,
    String? descripcionProductoDe,
    bool? disponible,
    String? fotoUrl,
    String? fotoUrlVideo,
    required String nombreProducto,
    String? nombreProductoOriginal,
    String? nombreProductoEn,
    String? nombreProductoDe,
    double? precioProducto,
    @Default(0) double? precioProducto2,
    List<String>? alergogenos,
    String? id,
    @Default(0) int cantidad,
    String? nota,
    bool? racion,
    @Default(1) num orden,
    bool? imgVertical,
    String? nombreRacion,
    String? nombreRacionEn,
    String? nombreRacionDe,
    String? nombreRacionMedia,
    String? nombreRacionMediaEn,
    String? nombreRacionMediaDe,
    List<ComplementoDto>? complementos,
    List<ModifierDto>? modifiers,
  }) = _ProductDto;

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);
}
