import 'package:freezed_annotation/freezed_annotation.dart';

part 'categoria_producto.freezed.dart';
part 'categoria_producto.g.dart';

@freezed
sealed class CategoriaProducto with _$CategoriaProducto {
  const factory CategoriaProducto({
    required String id,
    required String categoria,
    String? categoriaEn,
    String? categoriaDe,
    @Default('barra') String envio,
    String? icono,
    @Default(false) bool imgVertical,
    @Default(1) int orden,
  }) = _CategoriaProducto;

  factory CategoriaProducto.fromJson(Map<String, dynamic> json) =>
      _$CategoriaProductoFromJson(json);
}
