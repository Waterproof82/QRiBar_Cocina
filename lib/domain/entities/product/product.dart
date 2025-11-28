// Entidad Pura de Dominio (Aggregate Root)
import 'package:freezed_annotation/freezed_annotation.dart';
// ⭐ IMPORTACIONES DE OBJETOS DE VALOR (VOs)
import 'package:qribar_cocina/domain/value_objects/alergeno/alergeno.dart';
import 'package:qribar_cocina/domain/value_objects/complemento/complemento.dart';
import 'package:qribar_cocina/domain/value_objects/modifier/modifier.dart';

part 'product.freezed.dart';

@freezed
sealed class Product with _$Product {
  const Product._();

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

  // ===========================================================================
  // MÉTODOS DE DOMINIO (SRP: lógica de negocio encapsulada en la entidad)
  // ===========================================================================

  /// Obtiene el nombre formateado según si es ración completa o media.
  ///
  /// [esRacionCompleta] = true  → Ración COMPLETA → nombre normal
  /// [esRacionCompleta] = false → MEDIA ración   → nombre con sufijo
  String nombreFormateado({required bool esRacionCompleta}) {
    if (esRacionCompleta) {
      return nombre;
    }
    return '$nombre (${nombreRacionMedia ?? 'Media Ración'})';
  }

  /// Busca un producto por ID en una lista de productos.
  ///
  /// Método estático que pertenece a la entidad porque la búsqueda
  /// de productos es una operación de dominio relacionada con Product.
  ///
  /// Retorna `null` si no se encuentra (evita crear objetos "falsos").
  static Product? buscarEnLista(List<Product> productos, String idProducto) {
    for (final producto in productos) {
      if (producto.id == idProducto) {
        return producto;
      }
    }
    return null;
  }
}
