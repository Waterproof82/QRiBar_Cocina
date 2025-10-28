import 'package:freezed_annotation/freezed_annotation.dart';

part 'modifier_entity.freezed.dart';

@freezed
sealed class ModifierEntity with _$ModifierEntity {
  const factory ModifierEntity({
    required String name,
    required double increment,
    required String mainProduct,
  }) = _ModifierEntity;
}
