import 'package:qribar_cocina/app/enums/preferences_type_enum.dart';
import 'package:qribar_cocina/data/data_sources/local/preferences_local_datasource_contract.dart';
import 'package:qribar_cocina/features/onboarding/domain/ports/first_time_preferences_port.dart';

/// Adapter que implementa [FirstTimePreferencesPort] usando SharedPreferences.
///
/// Esta clase actúa como puente entre el dominio (Port) y la infraestructura
/// (PreferencesLocalDataSourceContract), siguiendo el patrón Ports & Adapters.
final class FirstTimePreferencesAdapter implements FirstTimePreferencesPort {
  final PreferencesLocalDataSourceContract _preferences;

  FirstTimePreferencesAdapter({
    required PreferencesLocalDataSourceContract preferences,
  }) : _preferences = preferences;

  @override
  Future<bool> isFirstTime() async {
    final value = _preferences.read<bool>(
      key: PreferencesTypeEnum.firstTime.type,
    );
    // Si es null, asumimos true (es la primera vez)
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
