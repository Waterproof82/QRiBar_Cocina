// DOMAIN LAYER: Value Object
import 'package:freezed_annotation/freezed_annotation.dart';

part 'complemento.freezed.dart';

@freezed
sealed class Complemento with _$Complemento {
  // Los VO se comparan por valor.
  const factory Complemento({
    required String id,
    required String nombre,
    // booleanos puros de negocio (eliminamos los '?' innecesarios)
    @Default(true) bool activo,
    @Default(false) bool incremento,
  }) = _Complemento;
}
