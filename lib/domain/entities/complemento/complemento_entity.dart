import 'package:freezed_annotation/freezed_annotation.dart';

part 'complemento_entity.freezed.dart';

@freezed
sealed class ComplementoEntity with _$ComplementoEntity {
  const factory ComplementoEntity({
    bool? activo,
    bool? incremento,
    String? id,
    String? nombre,
  }) = _ComplementoEntity;
}
