import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/domain/value_objects/complemento/complemento.dart';

part 'complemento_dto.freezed.dart';
part 'complemento_dto.g.dart';

@freezed
sealed class ComplementoDto with _$ComplementoDto {
  const ComplementoDto._();

  const factory ComplementoDto({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'nombre') String? nombre,
    @JsonKey(name: 'activo') bool? activo,
    @JsonKey(name: 'incremento') bool? incremento,
  }) = _ComplementoDto;

  factory ComplementoDto.fromJson(Map<String, dynamic> json) =>
      _$ComplementoDtoFromJson(json);

  Complemento toDomain() {
    return Complemento(
      id:
          id ??
          '', // El ID suele venir vacío del JSON y se inyecta desde la Key del mapa padre
      nombre: nombre ?? 'Complemento',
      activo: activo ?? true,
      incremento: incremento ?? false,
    );
  }
}
