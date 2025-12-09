// app/types/errors/network_error.dart
//
// ✅ REFACTORIZADO: Solo definición de tipos (SRP)
// La lógica de conversión está en converters/

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/app/types/errors/converters/exception_converter.dart';

part 'network_error.freezed.dart';

/// 🚨 Errores de red del dominio.
///
/// Responsabilidad ÚNICA (SRP): Definir los tipos de errores de red.
/// La conversión desde excepciones se delega a [ExceptionConverter].
@freezed
sealed class NetworkError with _$NetworkError {
  const factory NetworkError.badRequest() = _BadRequest;

  const factory NetworkError.badRequestListErrors(List<String> listErrors) =
      _BadRequestListErrors;

  const factory NetworkError.conflict() = _Conflict;

  const factory NetworkError.defaultError(String error) = _DefaultError;

  const factory NetworkError.formatException() = _FormatException;

  const factory NetworkError.internalServerError() = _InternalServerError;

  const factory NetworkError.methodNotAllowed() = _MethodNotAllowed;

  const factory NetworkError.noInternetConnection() = _NoInternetConnection;

  const factory NetworkError.notAcceptable() = _NotAcceptable;

  const factory NetworkError.notFound(String reason) = _NotFound;

  const factory NetworkError.notImplemented() = _NotImplemented;

  const factory NetworkError.requestCancelled() = _RequestCancelled;

  const factory NetworkError.requestTimeout() = _RequestTimeout;

  const factory NetworkError.sendTimeout() = _SendTimeout;

  const factory NetworkError.serviceUnavailable() = _ServiceUnavailable;

  const factory NetworkError.unableToProcess() = _UnableToProcess;

  const factory NetworkError.unauthorizedRequest() = _UnauthorizedRequest;

  const factory NetworkError.forbidden() = _Forbidden;

  const factory NetworkError.unexpectedError() = _UnexpectedError;

  const factory NetworkError.mockNotFoundError() = _MockNotFoundError;

  const factory NetworkError.infoNotMatching() = _InfoNotMatching;

  // Biometrics
  const factory NetworkError.noStoredCredentials() = _NoStoredCredentials;
  const factory NetworkError.biometricAuthFailed() = _BiometricAuthFailed;
  const factory NetworkError.biometricHardwareUnavailable() =
      _BiometricHardwareUnavailable;
  const factory NetworkError.biometricAuthCancelled() = _BiometricAuthCancelled;

  /// Convierte cualquier excepción a [NetworkError].
  ///
  /// Delega a [ExceptionConverter] para mantener SRP.
  /// @deprecated Usar [ExceptionConverter.convert] directamente para DIP.
  static NetworkError fromException(dynamic error) {
    const converter = ExceptionConverter();
    return converter.convert(error);
  }
}
