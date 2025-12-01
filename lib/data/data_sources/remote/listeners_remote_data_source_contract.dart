// data/data_sources/remote/listeners_remote_data_source_contract.dart
//
// ✅ Contrato compuesto que combina todas las interfaces segregadas.
// Cada interfaz está en su propio fichero en /contracts/

import 'package:qribar_cocina/data/data_sources/remote/contracts/contracts.dart';

export 'contracts/contracts.dart';

abstract interface class ListenersRemoteDataSourceContract
    implements
        StaticDataStreamsContract,
        DynamicDataStreamsContract,
        OrderCommandsContract,
        DataSourceLifecycleContract {}
