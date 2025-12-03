// data/data_sources/remote/interfaces/data_source_lifecycle.dart

import 'package:qribar_cocina/app/types/result.dart';

/// 🔄 Interface for DataSource lifecycle management.
///
/// Defines initialization and resource cleanup methods.
/// Use when you need to control DataSource lifecycle.
abstract interface class DataSourceLifecycle {
  /// Prepares the DataSource connection.
  /// Validates that requirements exist (e.g., idBar initialized).
  Future<Result<void>> initializeListeners();

  /// Releases DataSource resources.
  /// Note: Stream subscriptions are managed by the Repository.
  Future<void> dispose();
}
