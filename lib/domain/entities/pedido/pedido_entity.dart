import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/domain/entities/modifier/modifier_entity.dart';

part 'pedido_entity.freezed.dart';

@freezed
sealed class PedidoEntity with _$PedidoEntity {
  const factory PedidoEntity({
    required int cantidad,
    required String fecha,
    required String hora,
    required String mesa,
    required int numPedido,
    required String idProducto,
    required String estadoLinea,
    required String id,

    String? categoriaProducto,
    String? titulo,
    double? precioProducto,
    String? nota,
    @Default(1) int orden,
    @Default('barra') String envio,
    DateTime? fechaHora,
    @Default(false) bool enMarcha,
    bool? racion,

    List<ModifierEntity>? modifiers,
  }) = _PedidoEntity;
}
