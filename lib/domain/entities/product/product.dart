// Entidad Pura de Dominio (Aggregate Root)
import 'package:freezed_annotation/freezed_annotation.dart';
// ⭐ IMPORTACIONES DE OBJETOS DE VALOR (VOs)
import 'package:qribar_cocina/domain/value_objects/alergeno/alergeno.dart';
import 'package:qribar_cocina/domain/value_objects/complemento/complemento.dart';
import 'package:qribar_cocina/domain/value_objects/modifier/modifier.dart';

part 'product.freezed.dart';

@freezed
sealed class Product with _$Product {
  // Entidad con identidad: Product (Aggregate Root)
  const factory Product({
    // **CAMPOS FUNDAMENTALES (Entidad)**
    required String id,
    required String categoriaId, // ID del Agregado relacionado (Categoría)
    required String nombre, // Nombre canónico de negocio
    String? descripcion, // Descripción canónica de negocio
    required double precio, // Valor monetario clave
    // **CAMPOS DE ESTADO Y ORDEN (Negocio)**
    required bool disponible,
    required int orden,
    String? fotoUrl,

    // Campos de ración
    String? nombreRacion,
    String? nombreRacionMedia,

    // **COLECCIONES DE OBJETOS DE VALOR (VOs)**
    // Los VOs son inmutables y definen el valor dentro del Product (Agregado Raíz).
    required List<Alergeno> alergenos,
    required List<Complemento> complementos, // ⭐ CORREGIDO: Usar VO
    required List<Modifier> modifiers, // ⭐ CORREGIDO: Usar VO
  }) = _Product;
}
