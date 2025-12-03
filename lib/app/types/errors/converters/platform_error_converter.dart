// app/types/errors/converters/platform_error_converter.dart
//
// 🔄 Convertidor de PlatformException a NetworkError
// SRP: Única responsabilidad - convertir errores de plataforma (biometría)

import 'package:flutter/services.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';

/// 🔄 Convierte [PlatformException] a [NetworkError].
///
/// Responsabilidad ÚNICA (SRP): Mapear excepciones de plataforma
/// (especialmente biometría) a errores de red del dominio.
final class PlatformErrorConverter {
  const PlatformErrorConverter();

  /// Códigos que indican autenticación cancelada.
  static const _cancelledCodes = {'auth_canceled', 'AuthCancelled'};

  /// Códigos que indican hardware no disponible.
  static const _unavailableCodes = {
    'NotAvailable',
    'not_authenticated',
    'NotSupported',
  };

  /// Códigos que indican bloqueo por intentos.
  static const _lockedOutCodes = {'LockedOut', 'PermanentlyLockedOut'};

  /// Convierte una [PlatformException] al [NetworkError] correspondiente.
  NetworkError convert(PlatformException error) {
    final code = error.code;

    if (_cancelledCodes.contains(code)) {
      return const NetworkError.biometricAuthCancelled();
    }

    if (_unavailableCodes.contains(code)) {
      return const NetworkError.biometricHardwareUnavailable();
    }

    if (code == 'NotEnrolled') {
      return const NetworkError.noStoredCredentials();
    }

    if (_lockedOutCodes.contains(code)) {
      return const NetworkError.biometricAuthFailed();
    }

    // Para otros códigos, asume fallo de autenticación
    return const NetworkError.biometricAuthFailed();
  }
}
