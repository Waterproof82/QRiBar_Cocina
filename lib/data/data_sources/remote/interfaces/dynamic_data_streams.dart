// data/data_sources/remote/interfaces/dynamic_data_streams.dart

import 'package:qribar_cocina/data/dtos/firebase_change_dto.dart';

/// 📖 Interface for dynamic data streams (orders and tables).
///
/// These data change frequently in real-time.
/// Use when you need constantly updating data.
abstract interface class DynamicDataStreams {
  /// Unified orders stream.
  /// The payload includes 'mesaId' to identify the origin.
  Stream<FirebaseChangeDto> get rawOrdersStream;

  /// Stream of room/table changes.
  Stream<FirebaseChangeDto> get rawTablesStream;
}
