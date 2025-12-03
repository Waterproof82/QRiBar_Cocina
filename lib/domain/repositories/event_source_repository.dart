// domain/repositories/event_source_repository.dart (READ PORT)

import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';

/// Repository contract for the real-time event source (EDA).
///
/// Allows the Application/BLoC layer to receive pure Domain Events
/// without knowing the Repository implementation (DIP).
abstract interface class EventSourceRepository {
  /// Returns a Stream of pure Domain Events.
  Stream<DomainEvent> get domainEventsStream;

  /// Initializes the connection (Responsibility delegated to infrastructure).
  Future<Result<void>> initializeListeners();

  /// Releases resources.
  Future<void> dispose();
}
