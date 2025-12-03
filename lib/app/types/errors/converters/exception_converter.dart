// app/types/errors/converters/exception_converter.dart
//
// 🔄 Convertidor principal de Exception a NetworkError
// SRP: Orquesta la conversión delegando a convertidores especializados

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:qribar_cocina/app/types/errors/converters/dio_error_converter.dart';
import 'package:qribar_cocina/app/types/errors/converters/platform_error_converter.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';

/// 🔄 Convierte cualquier excepción a [NetworkError].
///
/// Responsabilidad ÚNICA (SRP): Orquestar la conversión de excepciones
/// delegando a convertidores especializados.
///
/// Principio DIP: Depende de abstracciones (convertidores inyectables).
final class ExceptionConverter {
  const ExceptionConverter({
    DioErrorConverter? dioConverter,
    PlatformErrorConverter? platformConverter,
  }) : _dioConverter = dioConverter ?? const DioErrorConverter(),
       _platformConverter = platformConverter ?? const PlatformErrorConverter();

  final DioErrorConverter _dioConverter;
  final PlatformErrorConverter _platformConverter;

  /// Convierte cualquier excepción al [NetworkError] correspondiente.
  NetworkError convert(dynamic error) {
    try {
      // PlatformException (biometría)
      if (error is PlatformException) {
        return _platformConverter.convert(error);
      }

      // FormatException
      if (error is FormatException) {
        return const NetworkError.formatException();
      }

      // Excepciones específicas
      if (error is Exception) {
        if (error is DioException) {
          return _dioConverter.convert(error);
        }
        if (error is SocketException) {
          return const NetworkError.noInternetConnection();
        }
        return const NetworkError.unexpectedError();
      }

      // Errores de tipo
      if (error.toString().contains('is not a subtype of')) {
        return const NetworkError.unableToProcess();
      }

      return const NetworkError.unexpectedError();
    } catch (_) {
      return const NetworkError.unexpectedError();
    }
  }
}
