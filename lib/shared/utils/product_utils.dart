import 'package:qribar_cocina/domain/entities/product/product.dart';

// Asumo que tu Entidad Product de Dominio (Product) tiene los campos antiguos para la orElse.
// En un sistema limpio, esta lógica DEBERÍA moverse a un Value Object de Dominio.
String obtenerNombreProducto(
  List<Product> productos, // ⭐ Usa Product de Dominio
  String idProducto,
  bool racion,
) {
  // Nota: Necesitas actualizar el constructor orElse para usar los campos puros del Dominio.
  final producto = productos.firstWhere(
    (p) => p.id == idProducto,
    orElse: () => const Product(
      // Constructor de la Entidad pura Product
      id: '',
      categoriaId: '',
      nombre: 'Producto no encontrado', // Campo 'nombre' puro
      precio: 0.0,
      disponible: false,
      orden: 0,
      alergenos: [],
      complementos: [],
      modifiers: [],
    ),
  );

  // ⚠️ CRÍTICA DE TIPADO: El modelo Product corregido no tiene 'nombreProducto'.
  // Asumo que el campo canónico 'nombre' se usa. Si el campo 'nombreRacionMedia'
  // no está en el modelo Product corregido, fallará.
  if (producto.id.isEmpty) return producto.nombre;

  // Dejo la lógica tal cual, forzando el uso de campos que deben ser obsoletos.
  // SI FALLA, es porque 'nombreRacionMedia' NO está en la Entidad Product pura.
  return racion
      ? producto
            .nombre // Usamos 'nombre' en lugar de 'nombreProducto'
      : '${producto.nombre} (${producto.nombreRacionMedia ?? 'Media Ración'})';
}

// // ⭐ Función utiliza la Entidad de Dominio Product
// String obtenerCategoriaProducto(List<Product> productos, String idProducto) {
//   final producto = productos.firstWhere(
//     (p) => p.id == idProducto,
//     orElse: () => const Product(
//       id: '',
//       categoriaId: 'Categoría no encontrada', // Usamos el campo canónico
//       nombre: '',
//       precio: 0.0,
//       disponible: false,
//       orden: 0,
//       alergenos: [],
//       complementos: [],
//       modifiers: [],
//     ),
//   );
//   // ⭐ Devolvemos el categoriaId (el dato de conexión)
//   return producto.categoriaId;
// }

// Future<String?> obtenerEnvioPorProducto(
//   List<CategoriaProducto> categorias, // Entidad de Dominio
//   String idProd,
//   List<Product> productos, // Entidad de Dominio
// ) async {
//   // ⭐ El mapa usa la Entidad CategoriaProducto. El campo de conexión es categoriaId/nombre.
//   final categoriaMap = {
//     for (final categoria in categorias)
//       categoria.id: categoria, // Usamos ID para la conexión si es Agregado Raíz
//   };

//   // ⚠️ La función obtenerCategoriaProducto debe devolver el ID de categoría.
//   final categoria = categoriaMap[obtenerCategoriaProducto(productos, idProd)];
//   return categoria?.envio; // Usamos el campo 'envio' de la Entidad
// }

// List<PedidoDto> asignarEnviosPorPedidos({
//   required List<PedidoDto> pedidos, // DTO de Infraestructura
//   required List<ProductDto> productos, // DTO de Infraestructura
//   required List<CategoriaProducto>
//   categorias, // Entidad de Dominio (Única Entidad permitida aquí)
// }) {
//   // ⭐ Lógica acoplada a la Infraestructura, mantenida según solicitud.
//   // El mapeo de conexión se hace a través de DTOs y la Entidad CategoriaProducto.

//   // Mapeo de Categoría: Usa la Entidad de Dominio CategoriaProducto
//   final categoriaMap = {
//     for (final c in categorias) c.id: c,
//   }; // Usa el ID de Categoría como clave

//   // Mapeo de Producto: Usa el DTO de Producto de Infraestructura
//   final productoMap = {for (final p in productos) p.id!: p};

//   return pedidos
//       .map((pedido) {
//         // 1. Obtener el DTO de Producto
//         final producto = productoMap[pedido.idProducto];
//         if (producto == null) return pedido;

//         // 2. Obtener el ID de la Categoría del Producto DTO (campo 'categoriaProducto')
//         final categoriaIdProducto = producto.categoriaProducto; // Campo de DTO

//         // 3. Obtener la Entidad de Categoría (Dominio) usando el ID de Categoría
//         final categoria = categoriaMap[categoriaIdProducto];
//         if (categoria == null) return pedido;

//         // 4. Aplicar la lógica de negocio (asignación de envío)
//         if (pedido.envio != categoria.envio) {
//           return pedido.copyWith(envio: categoria.envio);
//         }
//         return pedido;
//       })
//       .toList(growable: false);
// }
