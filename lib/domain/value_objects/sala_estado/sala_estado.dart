import 'package:freezed_annotation/freezed_annotation.dart';

part 'sala_estado.freezed.dart';
part 'sala_estado.g.dart';

@freezed
sealed class SalaEstado with _$SalaEstado {
  const factory SalaEstado({
    int? cantidad,
    String? categoria,
    String? estado,
    String? hora,
    String? horaUltimaActiva,
    String? fecha,
    String? id,
    String? idBar,
    String? mesa,
    String? sala,
    String? titulo,
    int? numPedido,
    int? personas,
    String? dibujo,
    String? horaUltimoPedido,
    String? horaUltimoPago,
    bool? callCamarero,
    bool? callPago,
    String? nombre,
    int? positionMap,
    String? qrLink,
  }) = _SalaEstado;

  factory SalaEstado.fromJson(Map<String, dynamic> json) =>
      _$SalaEstadoFromJson(json);
}
