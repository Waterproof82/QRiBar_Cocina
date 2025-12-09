import 'package:qribar_cocina/app/enums/preferences_type_enum.dart';
import 'package:qribar_cocina/data/data_sources/local/preferences_local_data_source.dart';
import 'package:qribar_cocina/features/onboarding/domain/repositories/first_time_preferences_repository.dart';

/// Implementation of [FirstTimePreferencesRepository] using SharedPreferences.
///
/// This class acts as a bridge between the domain (Repository) and infrastructure
/// (PreferencesLocalDataSource), following Clean Architecture principles.
final class FirstTimePreferencesRepositoryImpl
    implements FirstTimePreferencesRepository {
  final PreferencesLocalDataSource _preferences;

  FirstTimePreferencesRepositoryImpl({
    required PreferencesLocalDataSource preferences,
  }) : _preferences = preferences;

  @override
  Future<bool> isFirstTime() async {
    final value = _preferences.read<bool>(
      key: PreferencesTypeEnum.firstTime.type,
    );
    // If null, assume true (it's the first time)
    return value ?? true;
  }

  @override
  Future<void> markOnboardingComplete() async {
    await _preferences.write<bool>(
      key: PreferencesTypeEnum.firstTime.type,
      value: false,
    );
  }

  @override
  Future<void> resetFirstTime() async {
    await _preferences.write<bool>(
      key: PreferencesTypeEnum.firstTime.type,
      value: true,
    );
  }
}
