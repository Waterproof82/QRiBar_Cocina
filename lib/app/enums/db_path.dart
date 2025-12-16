/// Enum representing all database paths (collections/keys) for Firebase/Realtime Database.
/// Use methods for dynamic segments.
enum DbPath {
  products('productos'),
  categories('categorias'),
  categoryProducts('categoria_productos'),
  ordersManagement('gestion_pedidos'),
  localManagement('gestion_local'),
  localSheet('ficha_local'),
  tables('mesas');

  const DbPath(this.path);
  final String path;

  /// Returns a path with an ID appended (e.g., collection/id)
  String withId(String id) => '$path/$id';

  /// For nested paths, e.g., ficha_local/{id}/categoria_productos
  String nested([String? id, DbPath? child]) {
    if (id != null && child != null) {
      return '$path/$id/${child.path}';
    } else if (id != null) {
      return '$path/$id';
    } else {
      return path;
    }
  }
}
