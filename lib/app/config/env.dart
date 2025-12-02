import 'package:envied/envied.dart';
import 'package:qribar_cocina/app/config/app_environment.dart';

part 'env.g.dart';

@Envied(path: '.env', obfuscate: true)
abstract class Env {
  /// Sentry DSN for error tracking.
  /// Must be a valid Sentry DSN URL.
  @EnviedField(varName: 'SENTRY_DSN')
  static String sentryDsn = _Env.sentryDsn;

  /// Environment name from .env file (raw string)
  @EnviedField(
    varName: 'SENTRY_ENVIRONMENT',
    defaultValue: AppEnvironment.developmentValue,
  )
  static String environmentRaw = _Env.environmentRaw;

  /// Type-safe environment enum
  static AppEnvironment get environment =>
      AppEnvironment.fromString(environmentRaw);

  /// Check if running in production
  static bool get isProduction => environment == AppEnvironment.production;

  /// Check if running in development
  static bool get isDevelopment => environment == AppEnvironment.development;

  /// Check if running in staging
  static bool get isStaging => environment == AppEnvironment.staging;
}

/// Validates environment configuration at runtime.
///
/// Throws [EnvironmentValidationException] if validation fails.
class EnvironmentValidator {
  /// Validates all environment variables.
  /// Call this during app initialization.
  static void validate() {
    _validateSentryDsn();
  }

  /// Validates Sentry DSN format.
  static void _validateSentryDsn() {
    final dsn = Env.sentryDsn;

    if (dsn.isEmpty) {
      throw const EnvironmentValidationException(
        'SENTRY_DSN',
        'Sentry DSN cannot be empty',
      );
    }

    // Validate Sentry DSN format: https://<key>@<org>.ingest.sentry.io/<project>
    final sentryDsnRegex = RegExp(
      r'^https://[a-zA-Z0-9]+@[a-zA-Z0-9.-]+\.sentry\.io/\d+$',
    );

    if (!sentryDsnRegex.hasMatch(dsn)) {
      throw const EnvironmentValidationException(
        'SENTRY_DSN',
        'Invalid Sentry DSN format. Expected: https://<key>@<org>.ingest.sentry.io/<project-id>',
      );
    }
  }

  /// Check if Sentry is properly configured (DSN is valid).
  static bool get isSentryConfigured {
    try {
      _validateSentryDsn();
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Exception thrown when environment validation fails.
class EnvironmentValidationException implements Exception {
  /// Creates an [EnvironmentValidationException].
  const EnvironmentValidationException(this.variableName, this.message);

  /// The name of the environment variable that failed validation.
  final String variableName;

  /// The validation error message.
  final String message;

  @override
  String toString() =>
      'EnvironmentValidationException: $variableName - $message';
}
