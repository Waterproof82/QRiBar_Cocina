import 'package:qribar_cocina/data/dtos/complemento_dto.dart';
import 'package:qribar_cocina/data/dtos/modifier/modifier_dto.dart';

class ProductEntity {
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

  const ProductEntity({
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

  ProductEntity copyWith({
    String? categoriaProducto,
    double? costeProducto,
    String? descripcionProducto,
    String? descripcionProductoEn,
    String? descripcionProductoDe,
    bool? disponible,
    String? fotoUrl,
    String? fotoUrlVideo,
    String? nombreProducto,
    String? nombreProductoOriginal,
    String? nombreProductoEn,
    String? nombreProductoDe,
    double? precioProducto,
    double? precioProducto2,
    List<String>? alergogenos,
    String? id,
    int? cantidad,
    String? nota,
    bool? racion,
    num? orden,
    bool? imgVertical,
    String? nombreRacion,
    String? nombreRacionEn,
    String? nombreRacionDe,
    String? nombreRacionMedia,
    String? nombreRacionMediaEn,
    String? nombreRacionMediaDe,
    List<ComplementoDto>? complementos,
    List<ModifierDto>? modifiers,
  }) {
    return ProductEntity(
      categoriaProducto: categoriaProducto ?? this.categoriaProducto,
      costeProducto: costeProducto ?? this.costeProducto,
      descripcionProducto: descripcionProducto ?? this.descripcionProducto,
      descripcionProductoEn:
          descripcionProductoEn ?? this.descripcionProductoEn,
      descripcionProductoDe:
          descripcionProductoDe ?? this.descripcionProductoDe,
      disponible: disponible ?? this.disponible,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      fotoUrlVideo: fotoUrlVideo ?? this.fotoUrlVideo,
      nombreProducto: nombreProducto ?? this.nombreProducto,
      nombreProductoOriginal:
          nombreProductoOriginal ?? this.nombreProductoOriginal,
      nombreProductoEn: nombreProductoEn ?? this.nombreProductoEn,
      nombreProductoDe: nombreProductoDe ?? this.nombreProductoDe,
      precioProducto: precioProducto ?? this.precioProducto,
      precioProducto2: precioProducto2 ?? this.precioProducto2,
      alergogenos: alergogenos ?? this.alergogenos,
      id: id ?? this.id,
      cantidad: cantidad ?? this.cantidad,
      nota: nota ?? this.nota,
      racion: racion ?? this.racion,
      orden: orden ?? this.orden,
      imgVertical: imgVertical ?? this.imgVertical,
      nombreRacion: nombreRacion ?? this.nombreRacion,
      nombreRacionEn: nombreRacionEn ?? this.nombreRacionEn,
      nombreRacionDe: nombreRacionDe ?? this.nombreRacionDe,
      nombreRacionMedia: nombreRacionMedia ?? this.nombreRacionMedia,
      nombreRacionMediaEn: nombreRacionMediaEn ?? this.nombreRacionMediaEn,
      nombreRacionMediaDe: nombreRacionMediaDe ?? this.nombreRacionMediaDe,
      complementos: complementos ?? this.complementos,
      modifiers: modifiers ?? this.modifiers,
    );
  }
}
