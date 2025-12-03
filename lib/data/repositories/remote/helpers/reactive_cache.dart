// data/repositories/remote/helpers/reactive_cache.dart

import 'package:rxdart/rxdart.dart';

/// 🗃️ Generic reactive cache using BehaviorSubject.
///
/// Single Responsibility (SRP): Maintain a reactive cache of entities.
///
/// Features:
/// - Always has the latest value available (.value)
/// - New subscribers immediately receive the latest value
/// - Allows filtering the stream (e.g., only when it has data)
///
/// Pattern: BehaviorSubject wrapper with simplified API
final class ReactiveCache<K, V> {
  ReactiveCache() : _subject = BehaviorSubject<Map<K, V>>.seeded({});

  final BehaviorSubject<Map<K, V>> _subject;

  /// Current cache value (synchronous)
  Map<K, V> get value => _subject.value;

  /// Cache stream (for combineLatest, etc.)
  Stream<Map<K, V>> get stream => _subject.stream;

  /// Stream that only emits when cache has data
  Stream<Map<K, V>> get nonEmptyStream =>
      _subject.stream.where((cache) => cache.isNotEmpty);

  /// Does cache have data?
  bool get hasData => _subject.value.isNotEmpty;

  /// Updates the cache with new data
  void update(Map<K, V> data) {
    _subject.add(data);
  }

  /// Updates cache from a list using an ID extractor
  void updateFromList(List<V> items, K Function(V item) idExtractor) {
    final map = {for (final item in items) idExtractor(item): item};
    _subject.add(map);
  }

  /// Clears the cache
  void clear() {
    _subject.add({});
  }

  /// Releases resources
  Future<void> close() async {
    await _subject.close();
  }
}
