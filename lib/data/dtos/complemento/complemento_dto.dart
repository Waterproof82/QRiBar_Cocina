import 'package:freezed_annotation/freezed_annotation.dart';

part 'complemento_dto.freezed.dart';
part 'complemento_dto.g.dart';

@freezed
sealed class ComplementoDto with _$ComplementoDto {
  const factory ComplementoDto({
    bool? activo,
    bool? incremento,
    String? id,
    String? nombre,
  }) = _ComplementoDto;

  factory ComplementoDto.fromJson(Map<String, dynamic> json) =>
      _$ComplementoDtoFromJson(json);
}
