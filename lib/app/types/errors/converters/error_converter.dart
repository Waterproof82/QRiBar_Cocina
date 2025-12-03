// app/types/errors/converters/error_converter.dart
//
// 🔄 Converter centralizado para transformar excepciones a errores de dominio
// SRP: Única responsabilidad - centralizar conversión de errores
// DRY: Elimina duplicación del patrón RepositoryError.fromDataSourceError(NetworkError.fromException(e))

import 'package:qribar_cocina/app/types/errors/converters/exception_converter.dart';
import 'package:qribar_cocina/app/types/errors/converters/network_to_repo_converter.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';

/// 🔄 Converter centralizado para transformar excepciones a errores de dominio.
///
/// Responsabilidad ÚNICA (SRP): Centralizar la conversión de excepciones
/// a [RepositoryError] y [Result.failure].
///
/// Principios aplicados:
/// - SRP: Solo convierte errores
/// - DIP: Usa converters inyectables
/// - DRY: Elimina código duplicado en todo el proyecto
final class ErrorConverter {
  const ErrorConverter({
    ExceptionConverter? exceptionConverter,
    NetworkToRepoConverter? repoConverter,
  }) : _exceptionConverter = exceptionConverter ?? const ExceptionConverter(),
       _repoConverter = repoConverter ?? const NetworkToRepoConverter();

  final ExceptionConverter _exceptionConverter;
  final NetworkToRepoConverter _repoConverter;

  /// Instancia singleton para uso estático conveniente.
  static const instance = ErrorConverter();

  /// Convierte cualquier excepción a [RepositoryError].
  RepositoryError toRepositoryError(Object exception) {
    final networkError = _exceptionConverter.convert(exception);
    return _repoConverter.convert(networkError);
  }

  /// Convierte un [NetworkError] a [RepositoryError].
  RepositoryError fromNetworkError(NetworkError networkError) {
    return _repoConverter.convert(networkError);
  }

  /// Crea un [Result.failure] desde cualquier excepción.
  Result<T> toFailure<T>(Object exception) {
    return Result.failure(error: toRepositoryError(exception));
  }

  /// Ejecuta una operación async y envuelve errores automáticamente.
  ///
  /// Uso:
  /// ```dart
  /// final result = await ErrorConverter.instance.guard(() async {
  ///   return await someAsyncOperation();
  /// });
  /// ```
  Future<Result<T>> guard<T>(Future<T> Function() operation) async {
    try {
      final result = await operation();
      return Result.success(result);
    } catch (e) {
      return toFailure<T>(e);
    }
  }

  /// Ejecuta una operación sync y envuelve errores automáticamente.
  Result<T> guardSync<T>(T Function() operation) {
    try {
      final result = operation();
      return Result.success(result);
    } catch (e) {
      return toFailure<T>(e);
    }
  }

  /// Ejecuta una operación que retorna Result y envuelve errores inesperados.
  ///
  /// Útil cuando la operación ya maneja algunos errores pero queremos
  /// capturar excepciones no manejadas.
  Future<Result<T>> guardResult<T>(
    Future<Result<T>> Function() operation,
  ) async {
    try {
      return await operation();
    } catch (e) {
      return toFailure<T>(e);
    }
  }
}
