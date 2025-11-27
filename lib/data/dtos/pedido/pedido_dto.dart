import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/data/dtos/modifier/modifier_dto.dart';
import 'package:qribar_cocina/domain/entities/linea_pedido/linea_pedido.dart';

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
    @JsonKey(name: 'estado_linea') required String estadoLinea,
    String? nota,
    @Default(1) int orden,
    @Default('barra') String envio,
    DateTime? fechaHora,
    required String id,
    @JsonKey(name: 'en_marcha') @Default(false) bool enMarcha,
    List<ModifierDto>? modifiers,
    bool? racion,
  }) = _PedidoDto;

  factory PedidoDto.fromJson(Map<String, dynamic> json) =>
      _$PedidoDtoFromJson(json);

  DateTime extractFechaHora() {
    if (fechaHora != null) return fechaHora!;

    try {
      // 1. Normalización de formato fecha (DD-MM-YYYY -> YYYY-MM-DD)
      String fechaIso = fecha;
      if (fecha.contains('-')) {
        final parts = fecha.split('-');
        if (parts.length == 3) {
          // Asumimos que viene DD-MM-YYYY y lo pasamos a YYYY-MM-DD
          // parts[0]=Día, parts[1]=Mes, parts[2]=Año
          fechaIso = '${parts[2]}-${parts[1]}-${parts[0]}';
        }
      } else if (fecha.contains('/')) {
        final parts = fecha.split('/');
        if (parts.length == 3) {
          fechaIso = '${parts[2]}-${parts[1]}-${parts[0]}';
        }
      }

      // 2. Parseo estándar
      return DateTime.parse('$fechaIso $hora');
    } catch (e) {
      // ⚠️ Senior Tip: Nunca silencies errores de parseo en desarrollo sin un log.
      // log('❌ Error parseando fecha pedido ($id): $fecha $hora -> $e');

      // Fallback de seguridad para no romper la UI
      return DateTime.now();
    }
  }

  LineaPedido toDomainLine() {
    final domainModifiers =
        modifiers?.map((dto) => dto.toDomain()).toList() ?? [];

    return LineaPedido(
      id: id,
      productoId: idProducto,
      nombreProducto: titulo ?? 'Producto sin título',
      cantidad: cantidad,
      precioUnitario: precioProducto ?? 0.0,
      estado: estadoLinea,
      nota: nota,
      modifiers: domainModifiers,
      envio: envio,
      enMarcha: enMarcha,
    );
  }
}
