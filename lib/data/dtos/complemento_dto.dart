import 'dart:convert';

import 'package:qribar_cocina/domain/entities/complemento_entity.dart';

class ComplementoDto {
  final bool? activo;
  final bool? incremento;
  final String? id;
  final String? nombre;

  const ComplementoDto({this.activo, this.incremento, this.id, this.nombre});

  factory ComplementoDto.fromJson(String str) =>
      ComplementoDto.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ComplementoDto.fromMap(Map<String, dynamic> json) => ComplementoDto(
    activo: json['activo'],
    incremento: json['incremento'],
    id: json['id'],
    nombre: json['nombre'],
  );

  Map<String, dynamic> toMap() => {
    'activo': activo,
    'incremento': incremento,
    'id': id,
    'nombre': nombre,
  };

  ComplementoEntity toEntity() => ComplementoEntity(
    activo: activo,
    incremento: incremento,
    id: id,
    nombre: nombre,
  );

  factory ComplementoDto.fromEntity(ComplementoEntity entity) => ComplementoDto(
    activo: entity.activo,
    incremento: entity.incremento,
    id: entity.id,
    nombre: entity.nombre,
  );
}
