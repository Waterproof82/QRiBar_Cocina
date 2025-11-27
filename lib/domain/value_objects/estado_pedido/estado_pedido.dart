// domain/value_objects/estado_pedido.dart

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/app/enums/estado_pedido_enum.dart';

part 'estado_pedido.freezed.dart';

@freezed
abstract class EstadoPedido with _$EstadoPedido {
  // ⚠️ Constructor privado para Freezed
  const EstadoPedido._();

  /// Value Object que encapsula y valida el estado de un Pedido.
  const factory EstadoPedido(EstadoPedidoEnum value) = _EstadoPedido;

  // ✅ CORRECCIÓN CLAVE: Cambiamos 'value' por 'dbValue' para evitar el conflicto.
  String get dbValue => value.name;

  // ⚠️ Mapper de Dominio: Convierte el String crudo de la UI/Infraestructura a un VO.
  static EstadoPedido fromString(String rawStatus) {
    try {
      final enumValue = EstadoPedidoEnum.values.firstWhere(
        (e) => e.name == rawStatus,
      );
      return EstadoPedido(enumValue);
    } catch (_) {
      throw ArgumentError(
        'Valor de estado de pedido inválido: "$rawStatus". No existe en EstadoPedidoEnum.',
      );
    }
  }
}
