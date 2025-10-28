import 'package:qribar_cocina/data/dtos/product/product_dto.dart';
import 'package:qribar_cocina/data/mappers/complemento_mapper.dart';
import 'package:qribar_cocina/data/mappers/modifier_mapper.dart';
import 'package:qribar_cocina/domain/entities/product/product_entity.dart';

class ProductMapper {
  static ProductEntity fromDto(ProductDto dto) => ProductEntity(
    categoriaProducto: dto.categoriaProducto,
    costeProducto: dto.costeProducto,
    descripcionProducto: dto.descripcionProducto,
    descripcionProductoEn: dto.descripcionProductoEn,
    descripcionProductoDe: dto.descripcionProductoDe,
    disponible: dto.disponible,
    fotoUrl: dto.fotoUrl,
    fotoUrlVideo: dto.fotoUrlVideo,
    nombreProducto: dto.nombreProducto,
    nombreProductoOriginal: dto.nombreProductoOriginal,
    nombreProductoEn: dto.nombreProductoEn,
    nombreProductoDe: dto.nombreProductoDe,
    precioProducto: dto.precioProducto,
    precioProducto2: dto.precioProducto2,
    alergogenos: dto.alergogenos,
    id: dto.id,
    cantidad: dto.cantidad,
    nota: dto.nota,
    racion: dto.racion,
    orden: dto.orden,
    imgVertical: dto.imgVertical,
    nombreRacion: dto.nombreRacion,
    nombreRacionEn: dto.nombreRacionEn,
    nombreRacionDe: dto.nombreRacionDe,
    nombreRacionMedia: dto.nombreRacionMedia,
    nombreRacionMediaEn: dto.nombreRacionMediaEn,
    nombreRacionMediaDe: dto.nombreRacionMediaDe,
    complementos: dto.complementos
        ?.map((c) => ComplementoMapper.fromDto(c))
        .toList(),
    modifiers: dto.modifiers?.map((m) => ModifierMapper.fromDto(m)).toList(),
  );

  static ProductDto toDto(ProductEntity entity) => ProductDto(
    categoriaProducto: entity.categoriaProducto,
    costeProducto: entity.costeProducto,
    descripcionProducto: entity.descripcionProducto,
    descripcionProductoEn: entity.descripcionProductoEn,
    descripcionProductoDe: entity.descripcionProductoDe,
    disponible: entity.disponible,
    fotoUrl: entity.fotoUrl,
    fotoUrlVideo: entity.fotoUrlVideo,
    nombreProducto: entity.nombreProducto,
    nombreProductoOriginal: entity.nombreProductoOriginal,
    nombreProductoEn: entity.nombreProductoEn,
    nombreProductoDe: entity.nombreProductoDe,
    precioProducto: entity.precioProducto,
    precioProducto2: entity.precioProducto2,
    alergogenos: entity.alergogenos,
    id: entity.id,
    cantidad: entity.cantidad,
    nota: entity.nota,
    racion: entity.racion,
    orden: entity.orden,
    imgVertical: entity.imgVertical,
    nombreRacion: entity.nombreRacion,
    nombreRacionEn: entity.nombreRacionEn,
    nombreRacionDe: entity.nombreRacionDe,
    nombreRacionMedia: entity.nombreRacionMedia,
    nombreRacionMediaEn: entity.nombreRacionMediaEn,
    nombreRacionMediaDe: entity.nombreRacionMediaDe,
    complementos: entity.complementos
        ?.map((c) => ComplementoMapper.toDto(c))
        .toList(),
    modifiers: entity.modifiers?.map((m) => ModifierMapper.toDto(m)).toList(),
  );
}
