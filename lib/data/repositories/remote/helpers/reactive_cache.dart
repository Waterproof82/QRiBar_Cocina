// data/repositories/remote/helpers/reactive_cache.dart

import 'package:rxdart/rxdart.dart';

/// 🗃️ Caché reactiva genérica usando BehaviorSubject.
///
/// Responsabilidad ÚNICA (SRP): Mantener una caché reactiva de entidades.
///
/// Características:
/// - Siempre tiene el último valor disponible (.value)
/// - Nuevos suscriptores reciben inmediatamente el último valor
/// - Permite filtrar el stream (ej: solo cuando tenga datos)
///
/// Patrón: BehaviorSubject wrapper con API simplificada
final class ReactiveCache<K, V> {
  ReactiveCache() : _subject = BehaviorSubject<Map<K, V>>.seeded({});

  final BehaviorSubject<Map<K, V>> _subject;

  /// Valor actual de la caché (sincrónico)
  Map<K, V> get value => _subject.value;

  /// Stream de la caché (para combineLatest, etc.)
  Stream<Map<K, V>> get stream => _subject.stream;

  /// Stream que solo emite cuando la caché tiene datos
  Stream<Map<K, V>> get nonEmptyStream =>
      _subject.stream.where((cache) => cache.isNotEmpty);

  /// ¿Tiene datos la caché?
  bool get hasData => _subject.value.isNotEmpty;

  /// Actualiza la caché con nuevos datos
  void update(Map<K, V> data) {
    _subject.add(data);
  }

  /// Actualiza la caché desde una lista usando un extractor de ID
  void updateFromList(List<V> items, K Function(V item) idExtractor) {
    final map = {for (final item in items) idExtractor(item): item};
    _subject.add(map);
  }

  /// Limpia la caché
  void clear() {
    _subject.add({});
  }

  /// Libera recursos
  Future<void> close() async {
    await _subject.close();
  }
}
