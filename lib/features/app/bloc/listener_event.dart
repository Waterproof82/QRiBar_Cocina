import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';

part 'listener_event.freezed.dart';

@freezed
sealed class ListenerEvent with _$ListenerEvent {
  const factory ListenerEvent.startListening() = _StartListening;

  const factory ListenerEvent.domainEventReceived(DomainEvent domainEvent) =
      _DomainEventReceived;

  const factory ListenerEvent.updateEstadoPedido({
    required String idPedido,
    required String nuevoEstado,
    required String idMesa,
  }) = _UpdateEstadoPedido;

  const factory ListenerEvent.updateEnMarchaPedido({
    required String idPedido,
    required bool enMarcha,
    required String idMesa,
  }) = _UpdateEnMarchaPedido;

  const factory ListenerEvent.streamError(RepositoryError error) = _StreamError;

  const factory ListenerEvent.stopListening() = _StopListening;
}
