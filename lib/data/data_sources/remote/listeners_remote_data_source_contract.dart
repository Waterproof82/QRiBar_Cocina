// data/data_sources/remote/listeners_remote_data_source_contract.dart
//
// ✅ Contrato compuesto que combina todas las interfaces segregadas.
// Cada interfaz está en su propio fichero en /contracts/

import 'package:qribar_cocina/data/data_sources/remote/contracts/contracts.dart';

export 'contracts/contracts.dart';

/// 🎯 Contrato completo del DataSource remoto.
///
/// Combina todas las interfaces segregadas (ISP).
/// La implementación concreta implementa esta interfaz.
/// Los consumidores pueden depender solo de las interfaces que necesiten:
///
/// ```dart
/// // Solo lectura estática:
/// class ProductCache {
///   ProductCache({required StaticDataStreamsContract dataSource});
/// }
///
/// // Solo comandos:
/// class OrderService {
///   OrderService({required OrderCommandsContract dataSource});
/// }
/// ```
abstract interface class ListenersRemoteDataSourceContract
    implements
        StaticDataStreamsContract,
        DynamicDataStreamsContract,
        OrderCommandsContract,
        DataSourceLifecycleContract {}
