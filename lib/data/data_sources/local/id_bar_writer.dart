/// Interface for writing bar ID state (ISP - Interface Segregation Principle).
///
/// This abstraction allows dependent classes to only know about
/// the writing capabilities they need, following DIP.
abstract interface class IdBarWriter {
  /// Sets the bar's ID to a new value.
  void setIdBar(String newIdBar);
}
