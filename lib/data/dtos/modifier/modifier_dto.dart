import 'package:freezed_annotation/freezed_annotation.dart';

part 'modifier_dto.freezed.dart';
part 'modifier_dto.g.dart';

@freezed
sealed class ModifierDto with _$ModifierDto {
  const ModifierDto._();

  const factory ModifierDto({
    required String name,
    required double increment,
    required String mainProduct,
  }) = _ModifierDto;

  factory ModifierDto.fromJson(Map<String, dynamic> json) =>
      _$ModifierDtoFromJson(json);
}
