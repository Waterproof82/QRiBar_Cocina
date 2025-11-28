import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/domain/value_objects/modifier/modifier.dart';

part 'linea_pedido.freezed.dart';

@freezed
sealed class LineaPedido with _$LineaPedido {
  const factory LineaPedido({
    required String id,
    required String productoId,
    required String nombreProducto,
    required int cantidad,
    required double precioUnitario,
    required String estado,
    @Default(false) bool enMarcha,
    @Default(false) bool esRacion,
    required List<Modifier> modifiers,
    String? nota,
    @Default('barra') String envio,
  }) = _LineaPedido;
}
