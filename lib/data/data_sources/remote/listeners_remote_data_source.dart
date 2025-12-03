// data/data_sources/remote/listeners_remote_data_source.dart
//
// 🎯 Composite Data Source interface for remote listeners (Firebase).
// Re-exports segregated interfaces for convenience.

import 'package:qribar_cocina/data/data_sources/remote/interfaces/interfaces.dart';

// Re-export segregated interfaces so consumers can import from one place
export 'package:qribar_cocina/data/data_sources/remote/interfaces/interfaces.dart';

/// 🎯 Composite interface combining all segregated interfaces.
///
/// Implementations must provide all capabilities:
/// - [StaticDataStreams]: Products and categories streams
/// - [DynamicDataStreams]: Orders and tables streams
/// - [OrderCommands]: Write operations on orders (CQRS)
/// - [DataSourceLifecycle]: Initialization and cleanup
///
/// Consumers should depend on the specific interface they need (ISP).
/// Example:
/// ```dart
/// // ✅ Good - depends only on what it needs
/// class MyService {
///   MyService({required StaticDataStreams dataSource});
/// }
///
/// // ❌ Avoid - depends on more than needed
/// class MyService {
///   MyService({required ListenersRemoteDataSource dataSource});
/// }
/// ```
abstract interface class ListenersRemoteDataSource
    implements
        StaticDataStreams,
        DynamicDataStreams,
        OrderCommands,
        DataSourceLifecycle {}
