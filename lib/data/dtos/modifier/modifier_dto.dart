import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/domain/value_objects/modifier/modifier.dart';

part 'modifier_dto.freezed.dart';
part 'modifier_dto.g.dart';

@freezed
sealed class ModifierDto with _$ModifierDto {
  const ModifierDto._();

  const factory ModifierDto({
    @JsonKey(name: 'name') required String name,
    @JsonKey(name: 'increment') required double increment,
    @JsonKey(name: 'mainProduct') String? mainProduct,
  }) = _ModifierDto;

  factory ModifierDto.fromJson(Map<String, dynamic> json) =>
      _$ModifierDtoFromJson(json);

  Modifier toDomain() {
    return Modifier(
      name: name,
      increment: increment,
      mainProductId: mainProduct ?? '',
    );
  }
}
