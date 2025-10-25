import 'dart:convert';

import 'package:qribar_cocina/data/dtos/complemento_dto.dart';
import 'package:qribar_cocina/data/dtos/modifier/modifier_dto.dart';
import 'package:qribar_cocina/domain/entities/product_entity.dart';

class ProductDto {
  final String categoriaProducto;
  final double? costeProducto;
  final String? descripcionProducto;
  final String? descripcionProductoEn;
  final String? descripcionProductoDe;
  final bool? disponible;
  final String? fotoUrl;
  final String? fotoUrlVideo;
  final String nombreProducto;
  final String? nombreProductoOriginal;
  final String? nombreProductoEn;
  final String? nombreProductoDe;
  final double? precioProducto;
  final double? precioProducto2;
  final List<String>? alergogenos;
  final String? id;
  final int cantidad;
  final String? nota;
  final bool? racion;
  final num? orden;
  final bool? imgVertical;
  final String? nombreRacion;
  final String? nombreRacionEn;
  final String? nombreRacionDe;
  final String? nombreRacionMedia;
  final String? nombreRacionMediaEn;
  final String? nombreRacionMediaDe;
  final List<ComplementoDto>? complementos;
  final List<ModifierDto>? modifiers;

  ProductDto({
    required this.categoriaProducto,
    this.costeProducto,
    this.descripcionProducto,
    this.descripcionProductoEn,
    this.descripcionProductoDe,
    this.disponible,
    this.fotoUrl,
    this.fotoUrlVideo,
    required this.nombreProducto,
    this.nombreProductoOriginal,
    this.nombreProductoEn,
    this.nombreProductoDe,
    this.precioProducto,
    this.precioProducto2 = 0,
    this.alergogenos,
    this.cantidad = 0,
    this.nota,
    this.racion,
    this.orden = 1,
    this.imgVertical,
    this.id,
    this.nombreRacion,
    this.nombreRacionEn,
    this.nombreRacionDe,
    this.nombreRacionMedia,
    this.nombreRacionMediaEn,
    this.nombreRacionMediaDe,
    this.complementos,
    this.modifiers,
  });

  factory ProductDto.fromJson(String str) =>
      ProductDto.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ProductDto.fromMap(Map<String, dynamic> json) => ProductDto(
    alergogenos: json['alergogenos'] != null
        ? List<String>.from(json['alergogenos'])
        : null,
    categoriaProducto: json['categoria_producto'],
    costeProducto: json['coste_producto'] != null
        ? json['coste_producto'].toDouble()
        : null,
    disponible: json['disponible'],
    descripcionProducto: json['descripcion_producto'],
    descripcionProductoEn: json['descripcion_producto_en'],
    descripcionProductoDe: json['descripcion_producto_de'],
    fotoUrl: json['foto_url'],
    fotoUrlVideo: json['foto_url_video'],
    nombreProducto: json['nombre_producto'],
    nombreProductoOriginal: json['nombre_producto_original'],
    nombreProductoEn: json['nombre_producto_en'],
    nombreProductoDe: json['nombre_producto_de'],
    precioProducto: json['precio_producto'] != null
        ? json['precio_producto'].toDouble()
        : null,
    precioProducto2: json['precio_producto2'] != null
        ? json['precio_producto2'].toDouble()
        : null,
    nota: json['nota'],
    racion: json['racion'],
    nombreRacion: json['nombre_racion'],
    nombreRacionMedia: json['nombre_racion_media'],
    nombreRacionEn: json['nombre_racion_en'],
    nombreRacionMediaEn: json['nombre_racion_media_en'],
    nombreRacionDe: json['nombre_racion_de'],
    nombreRacionMediaDe: json['nombre_racion_media_de'],
    complementos: json['complementos'] != null
        ? List<ComplementoDto>.from(
            json['complementos'].map((x) => ComplementoDto.fromMap(x)),
          )
        : null,
    modifiers: json['modifiers'] != null
        ? (json['modifiers'] as List)
              .map((x) => ModifierDto.fromJson(x as Map<String, dynamic>))
              .toList()
        : null,
    id: json['id'],
    cantidad: json['cantidad'] ?? 0,
    orden: json['orden'] ?? 1,
    imgVertical: json['img_vertical'],
  );

  Map<String, dynamic> toMap() => {
    'alergogenos': alergogenos,
    'categoria_producto': categoriaProducto,
    'coste_producto': costeProducto,
    'descripcion_producto': descripcionProducto,
    'descripcion_producto_en': descripcionProductoEn,
    'descripcion_producto_de': descripcionProductoDe,
    'disponible': disponible,
    'foto_url': fotoUrl,
    'foto_url_video': fotoUrlVideo,
    'nombre_producto': nombreProducto,
    'nombre_producto_original': nombreProductoOriginal,
    'nombre_producto_en': nombreProductoEn,
    'nombre_producto_de': nombreProductoDe,
    'precio_producto': precioProducto,
    'precio_producto2': precioProducto2,
    'nota': nota,
    'racion': racion,
    'nombre_racion': nombreRacion,
    'nombre_racion_media': nombreRacionMedia,
    'nombre_racion_en': nombreRacionEn,
    'nombre_racion_media_en': nombreRacionMediaEn,
    'nombre_racion_de': nombreRacionDe,
    'nombre_racion_media_de': nombreRacionMediaDe,
    'complementos': complementos,
    'modifiers': modifiers,
    'id': id,
    'cantidad': cantidad,
    'orden': orden,
    'img_vertical': imgVertical,
  };

  ProductEntity toEntity() => ProductEntity(
    categoriaProducto: categoriaProducto,
    costeProducto: costeProducto,
    descripcionProducto: descripcionProducto,
    descripcionProductoEn: descripcionProductoEn,
    descripcionProductoDe: descripcionProductoDe,
    disponible: disponible,
    fotoUrl: fotoUrl,
    fotoUrlVideo: fotoUrlVideo,
    nombreProducto: nombreProducto,
    nombreProductoOriginal: nombreProductoOriginal,
    nombreProductoEn: nombreProductoEn,
    nombreProductoDe: nombreProductoDe,
    precioProducto: precioProducto,
    precioProducto2: precioProducto2,
    alergogenos: alergogenos,
    id: id,
    cantidad: cantidad,
    nota: nota,
    racion: racion,
    orden: orden,
    imgVertical: imgVertical,
    nombreRacion: nombreRacion,
    nombreRacionEn: nombreRacionEn,
    nombreRacionDe: nombreRacionDe,
    nombreRacionMedia: nombreRacionMedia,
    nombreRacionMediaEn: nombreRacionMediaEn,
    nombreRacionMediaDe: nombreRacionMediaDe,
    complementos: complementos,
    modifiers: modifiers,
  );

  factory ProductDto.fromEntity(ProductEntity entity) => ProductDto(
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
    complementos: entity.complementos,
    modifiers: entity.modifiers,
  );
}
