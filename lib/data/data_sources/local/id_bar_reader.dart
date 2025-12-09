/// Interface for reading bar ID state (ISP - Interface Segregation Principle).
///
/// This abstraction allows dependent classes to only know about
/// the reading capabilities they need, following DIP.
abstract interface class IdBarReader {
  /// Checks if the bar's ID has been set.
  bool get hasIdBar;

  /// Retrieves the bar's ID.
  /// Throws [StateError] if the ID has not been initialized.
  String get idBar;
}
