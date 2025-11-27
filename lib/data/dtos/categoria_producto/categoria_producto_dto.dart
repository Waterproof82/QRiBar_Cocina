import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';

part 'categoria_producto_dto.freezed.dart';
part 'categoria_producto_dto.g.dart';

@freezed
sealed class CategoriaProductoDto with _$CategoriaProductoDto {
  const CategoriaProductoDto._();

  const factory CategoriaProductoDto({
    required String id,
    @JsonKey(name: 'categoria') required String categoria,

    // ⭐ VITAL: Lee esto de Firebase. Si en Firebase es null, usa 'barra'.
    @Default('barra') String envio,

    @Default(1) int orden,
    // ... otros campos
  }) = _CategoriaProductoDto;

  factory CategoriaProductoDto.fromJson(Map<String, dynamic> json) =>
      _$CategoriaProductoDtoFromJson(json);

  CategoriaProducto toDomain() {
    return CategoriaProducto(
      id: id,
      nombre: categoria,
      slug: categoria.toLowerCase().replaceAll(' ', '-'),
      orden: orden,
      // Pasamos el valor al dominio
      envio: envio,
    );
  }
}
