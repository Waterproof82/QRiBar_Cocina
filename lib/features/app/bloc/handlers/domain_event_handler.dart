// features/app/bloc/handlers/domain_event_handler.dart

import 'package:qribar_cocina/features/app/bloc/listener_state.dart';

/// 🛡️ ISP: Interfaz segregada para manejar un tipo específico de datos.
/// Cada handler tiene UNA SOLA responsabilidad (SRP).
abstract interface class DomainDataHandler<T> {
  /// Procesa los datos entrantes y retorna el nuevo estado.
  ///
  /// [incomingData] - Lista de datos recibidos del dominio.
  /// [currentState] - Estado actual del BLoC (debe ser DataListenerState).
  ///
  /// Retorna el nuevo [DataListenerState] con los datos actualizados,
  /// o `null` si el estado actual no es válido.
  DataListenerState? handle(
    List<T> incomingData,
    DataListenerState currentState,
  );
}
