// lib/data/dtos/modifier/modifier_dto.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/domain/entities/modifier/modifier_entity.dart';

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

  factory ModifierDto.fromEntity(ModifierEntity entity) => ModifierDto(
    name: entity.name,
    increment: entity.increment,
    mainProduct: entity.mainProduct,
  );

  ModifierEntity get toEntity => ModifierEntity(
    name: name,
    increment: increment,
    mainProduct: mainProduct,
  );
}
