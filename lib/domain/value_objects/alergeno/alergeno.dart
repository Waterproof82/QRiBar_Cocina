// DOMAIN LAYER: Value Object (VO)
import 'package:freezed_annotation/freezed_annotation.dart';

part 'alergeno.freezed.dart';

@freezed
sealed class Alergeno with _$Alergeno {
  // Un VO debe ser inmutable y se compara por valor.
  const factory Alergeno({
    // El nombre es el valor de negocio clave.
    required String nombre,
    // Podríamos añadir validación aquí si el nombre debe ser uno de un set de valores.
  }) = _Alergeno;
}
