// lib/data/dtos/pedido/pedido_dto.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/data/dtos/modifier/modifier_dto.dart';

part 'pedido_dto.freezed.dart';
part 'pedido_dto.g.dart';

@freezed
sealed class PedidoDto with _$PedidoDto {
  const PedidoDto._();

  const factory PedidoDto({
    required int cantidad,
    String? categoriaProducto,
    required String fecha,
    required String hora,
    String? titulo,
    double? precioProducto,
    required String mesa,
    required int numPedido,
    required String idProducto,
    required String estadoLinea,
    String? nota,
    @Default(1) int orden,
    @Default('barra') String envio,
    DateTime? fechaHora,
    required String id,
    @Default(false) bool enMarcha,
    List<ModifierDto>? modifiers,
    bool? racion,
  }) = _PedidoDto;

  factory PedidoDto.fromJson(Map<String, dynamic> json) =>
      _$PedidoDtoFromJson(json);
}
