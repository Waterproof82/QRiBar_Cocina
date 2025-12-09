import 'package:qribar_cocina/app/enums/preferences_type_enum.dart';
import 'package:qribar_cocina/data/data_sources/local/localization_local_data_source.dart';
import 'package:qribar_cocina/data/data_sources/local/preferences_local_data_source.dart';

/// A final class that implements [LocalizationLocalDataSource].
///
/// This class handles caching and retrieving the local language code
/// using a [PreferencesLocalDataSource].
final class LocalizationLocalDataSourceImpl
    implements LocalizationLocalDataSource {
  /// The contract for interacting with local preferences.
  final PreferencesLocalDataSource _preferences;

  /// Creates an instance of [LocalizationLocalDataSourceImpl].
  ///
  /// Requires a [preferences] contract to manage local data storage.
  const LocalizationLocalDataSourceImpl({
    required PreferencesLocalDataSource preferences,
  }) : _preferences = preferences;

  @override
  /// Caches the provided [localeCode] in local preferences.
  ///
  /// The locale code is stored using [PreferencesTypeEnum.localeCode.name] as the key.
  Future<void> cacheLocalLanguageCode(String localeCode) =>
      _preferences.write<String>(
        key: PreferencesTypeEnum.localeCode.name,
        value: localeCode,
      );

  @override
  /// Retrieves the cached local language code from preferences.
  ///
  /// If no locale code is found, it defaults to 'es' (Spanish).
  String getCachedLocalLanguageCode() =>
      _preferences.read<String>(key: PreferencesTypeEnum.localeCode.name) ??
      'es';
}
