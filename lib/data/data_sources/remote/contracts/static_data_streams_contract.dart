// data/data_sources/remote/contracts/static_data_streams_contract.dart

import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart';

/// 📖 Contrato para streams de datos estáticos (productos y categorías).
///
/// Estos datos cambian raramente y se cachean en el Repository.
/// Úsalo cuando solo necesites leer datos de catálogo.
abstract interface class StaticDataStreamsContract {
  /// Stream de cambios en productos.
  Stream<FirebaseChangeDto> get rawProductsStream;

  /// Stream de cambios en categorías de productos.
  Stream<FirebaseChangeDto> get rawCategoriesStream;
}
