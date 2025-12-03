// data/data_sources/remote/interfaces/static_data_streams.dart

import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart';

/// 📖 Interface for static data streams (products and categories).
///
/// These data change rarely and are cached in the Repository.
/// Use when you only need to read catalog data.
abstract interface class StaticDataStreams {
  /// Stream of product changes.
  Stream<FirebaseChangeDto> get rawProductsStream;

  /// Stream of product category changes.
  Stream<FirebaseChangeDto> get rawCategoriesStream;
}
