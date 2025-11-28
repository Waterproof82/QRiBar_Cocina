import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/data/dtos/modifier/modifier_dto.dart';
import 'package:qribar_cocina/domain/entities/linea_pedido/linea_pedido.dart';

part 'pedido_dto.freezed.dart';
part 'pedido_dto.g.dart';

@freezed
sealed class PedidoDto with _$PedidoDto {
  const PedidoDto._();

  const factory PedidoDto({
    // =========================================================================
    // IDENTIFICADORES (Firebase: camelCase)
    // =========================================================================
    @JsonKey(name: 'id') required String id,
    @JsonKey(name: 'idProducto') required String idProducto,
    @JsonKey(name: 'numPedido') required int numPedido,

    // =========================================================================
    // DATOS DEL PEDIDO
    // =========================================================================
    @JsonKey(name: 'mesa') required String mesa,
    @JsonKey(name: 'cantidad') required int cantidad,
    @JsonKey(name: 'precio_producto') double? precioProducto,
    @JsonKey(name: 'titulo') String? titulo,
    @JsonKey(name: 'nota') String? nota,
    @JsonKey(name: 'racion') bool? racion,

    // =========================================================================
    // FECHA Y HORA
    // =========================================================================
    @JsonKey(name: 'fecha') required String fecha,
    @JsonKey(name: 'hora') required String hora,

    // =========================================================================
    // ESTADO Y CONTROL (Firebase: snake_case)
    // =========================================================================
    @JsonKey(name: 'estado_linea') required String estadoLinea,
    @JsonKey(name: 'en_marcha') @Default(false) bool enMarcha,
    @JsonKey(name: 'envio') @Default('barra') String envio,
    @JsonKey(name: 'orden') @Default(1) int orden,

    // =========================================================================
    // RELACIONES
    // =========================================================================
    @JsonKey(name: 'categoria_producto') String? categoriaProducto,
    @JsonKey(name: 'modifiers') List<ModifierDto>? modifiers,
  }) = _PedidoDto;

  factory PedidoDto.fromJson(Map<String, dynamic> json) =>
      _$PedidoDtoFromJson(json);

  DateTime extractFechaHora() {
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
