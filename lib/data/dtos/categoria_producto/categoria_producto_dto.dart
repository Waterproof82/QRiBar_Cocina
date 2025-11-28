import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';

part 'categoria_producto_dto.freezed.dart';
part 'categoria_producto_dto.g.dart';

@freezed
sealed class CategoriaProductoDto with _$CategoriaProductoDto {
  const CategoriaProductoDto._();

  const factory CategoriaProductoDto({
    // Identificador
    @JsonKey(name: 'id') required String id,

    // Datos
    @JsonKey(name: 'categoria') required String categoria,
    @JsonKey(name: 'envio') @Default('barra') String envio,
    @JsonKey(name: 'orden') @Default(1) int orden,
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
