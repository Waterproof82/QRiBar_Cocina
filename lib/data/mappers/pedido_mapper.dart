// // lib/data/mappers/pedido_mapper.dart

// import 'package:qribar_cocina/data/dtos/pedido/pedido_dto.dart';
// import 'package:qribar_cocina/domain/entities/pedido/pedido_entity.dart';

// class PedidoMapper {
//   // Método estático para mapear DTO a Entity
//   static PedidoEntity fromDto(PedidoDto dto) {
//     return PedidoEntity(
//       cantidad: dto.cantidad,
//       categoriaProducto: dto.categoriaProducto,
//       fecha: dto.fecha,
//       hora: dto.hora,
//       titulo: dto.titulo,
//       precioProducto: dto.precioProducto,
//       mesa: dto.mesa,
//       numPedido: dto.numPedido,
//       idProducto: dto.idProducto,
//       estadoLinea: dto.estadoLinea,
//       nota: dto.nota,
//       orden: dto.orden,
//       envio: dto.envio,
//       fechaHora: dto.fechaHora,
//       id: dto.id,
//       enMarcha: dto.enMarcha,
//       racion: dto.racion,

//       // Llamamos al Mapper del Modifier para la lista anidada:
//       // Si ModifierMapper.fromDto es un método estático
//       modifiers: dto.modifiers?.map(ModifierMapper.fromDto).toList(),
//       // Si el DTO aún tiene el getter, sería:
//       // modifiers: dto.modifiers?.map((m) => m.toEntity).toList(),
//     );
//   }
// }
