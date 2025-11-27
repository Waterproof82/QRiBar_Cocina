import 'package:freezed_annotation/freezed_annotation.dart';

part 'categoria_producto.freezed.dart';

@freezed
sealed class CategoriaProducto with _$CategoriaProducto {
  // ⬅️ Usa 'sealed'
  const factory CategoriaProducto({
    required String id,
    required String nombre,
    required int orden,
    required String slug,
    required String envio,
  }) = _CategoriaProducto; // ⬅️ La redirección es obligatoria
}
