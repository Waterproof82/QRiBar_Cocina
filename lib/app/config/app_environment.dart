/// Available application environments.
enum AppEnvironment {
  /// Local development
  development(AppEnvironment.developmentValue),

  /// Testing/QA environment
  staging(AppEnvironment.stagingValue),

  /// Live production environment
  production(AppEnvironment.productionValue);

  const AppEnvironment(this.value);

  /// The string value used by Sentry and other services
  final String value;

  /// Constant values for use in annotations (envied defaultValue)
  static const String developmentValue = 'development';
  static const String stagingValue = 'staging';
  static const String productionValue = 'production';

  /// Parse environment string to enum, defaults to development if invalid
  static AppEnvironment fromString(String value) {
    return AppEnvironment.values.firstWhere(
      (e) => e.value == value.toLowerCase(),
      orElse: () => AppEnvironment.development,
    );
  }
}
