// DOMAIN LAYER: Value Object
import 'package:freezed_annotation/freezed_annotation.dart';

part 'modifier.freezed.dart';

@freezed
sealed class Modifier with _$Modifier {
  // Los VO se comparan por valor.
  const factory Modifier({
    required String name,
    required double increment,
    required String mainProductId,
    // Si la Entidad Product ya lo contiene, este campo es redundante y acopla.
    // Asumo que 'mainProduct' es un detalle de la fuente de datos.
  }) = _Modifier;
}
