// lib/data/dtos/pedido/pedido_dto.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/data/dtos/modifier/modifier_dto.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido_entity.dart';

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

  PedidoEntity get toEntity {
    return PedidoEntity(
      cantidad: cantidad,
      categoriaProducto: categoriaProducto,
      fecha: fecha,
      hora: hora,
      titulo: titulo,
      precioProducto: precioProducto,
      mesa: mesa,
      numPedido: numPedido,
      idProducto: idProducto,
      estadoLinea: estadoLinea,
      nota: nota,
      orden: orden,
      envio: envio,
      fechaHora: fechaHora,
      id: id,
      enMarcha: enMarcha,
      racion: racion,
      modifiers: modifiers?.map((dto) => dto.toEntity).toList(),
    );
  }
}
