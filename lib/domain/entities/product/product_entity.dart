import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/domain/entities/complemento/complemento_entity.dart';
import 'package:qribar_cocina/domain/entities/modifier/modifier_entity.dart';

part 'product_entity.freezed.dart';

@freezed
sealed class ProductEntity with _$ProductEntity {
  const ProductEntity._();

  const factory ProductEntity({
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
    List<ComplementoEntity>? complementos,
    List<ModifierEntity>? modifiers,
  }) = _ProductEntity;

  ProductEntity copyWithModified({
    List<ComplementoEntity>? complementos,
    List<ModifierEntity>? modifiers,
  }) => copyWith(
    complementos: complementos ?? this.complementos,
    modifiers: modifiers ?? this.modifiers,
  );
}
