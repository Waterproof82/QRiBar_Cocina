// data/data_sources/remote/contracts/data_source_lifecycle_contract.dart

import 'package:qribar_cocina/app/types/result.dart';

/// 🔄 Contrato para gestión del ciclo de vida del DataSource.
///
/// Define métodos de inicialización y limpieza de recursos.
abstract interface class DataSourceLifecycleContract {
  /// Prepara la conexión del DataSource.
  /// Valida que existan los requisitos (ej: idBar inicializado).
  Future<Result<void>> initializeListeners();

  /// Libera recursos del DataSource.
  /// Nota: Las suscripciones a streams las gestiona el Repository.
  Future<void> dispose();
}
