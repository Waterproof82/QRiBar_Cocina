// data/mappers/helpers/category_resolver.dart

import 'dart:developer';

import 'package:qribar_cocina/data/mappers/helpers/string_normalizer.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';

/// 🔍 Resolutor de categorías para productos.
///
/// Responsabilidad ÚNICA (SRP): Resolver la categoría de un producto
/// usando múltiples estrategias (ID exacto, nombre normalizado).
final class CategoryResolver {
  CategoryResolver({
    required Map<String, CategoriaProducto> categoryCache,
    StringNormalizer? normalizer,
  }) : _categoryCache = categoryCache,
       _normalizer = normalizer ?? const StringNormalizer() {
    // Pre-construye índice por nombre normalizado
    _categoryByNameMap = {
      for (final cat in categoryCache.values)
        _normalizer.normalize(cat.nombre): cat,
    };
  }

  final Map<String, CategoriaProducto> _categoryCache;
  final StringNormalizer _normalizer;
  late final Map<String, CategoriaProducto> _categoryByNameMap;

  /// Resuelve la categoría para un producto.
  ///
  /// Estrategias de búsqueda:
  /// 1. ID exacto en el caché
  /// 2. Nombre normalizado
  ///
  /// Retorna null si no encuentra la categoría.
  CategoriaProducto? resolve(Product? product) {
    if (product == null) return null;

    final String linkKeyRaw = product.categoriaId.toString();
    final String linkKeyNorm = _normalizer.normalize(linkKeyRaw);

    // INTENTO 1: ID exacto (Firebase ID)
    var category = _categoryCache[linkKeyRaw];

    // INTENTO 2: Nombre Normalizado ("desayuno" == "desayuno")
    if (category == null) {
      category = _categoryByNameMap[linkKeyNorm];
    }

    // Log de depuración si falla
    if (category == null) {
      log('❌ FALLO CRÍTICO para "${product.nombre}"');
      log('   Producto apunta a: "$linkKeyRaw" (Normalizado: "$linkKeyNorm")');
      log('   Comparando contra ${_categoryByNameMap.length} categorías:');

      // Buscamos si hay algo parecido
      final posibleMatch = _categoryByNameMap.keys.firstWhere(
        (k) => k.contains(linkKeyNorm) || linkKeyNorm.contains(k),
        orElse: () => 'NINGUNA',
      );
      log('   Coincidencia más cercana: $posibleMatch');
    }

    return category;
  }
}
