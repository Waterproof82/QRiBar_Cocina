import 'package:qribar_cocina/app/enums/preferences_type_enum.dart';
import 'package:qribar_cocina/data/data_sources/local/preferences_local_datasource_contract.dart';
import 'package:qribar_cocina/features/onboarding/domain/usecases/first_time_usecase.dart';

final class FirstTimeUseCaseImpl implements FirstTimeUseCase {
  final PreferencesLocalDataSourceContract _preferences;

  FirstTimeUseCaseImpl({
    required PreferencesLocalDataSourceContract preferences,
  }) : _preferences = preferences;

  @override
  Future<bool> isFirstTime() async {
    final value = await _preferences.read<bool>(
      key: PreferencesTypeEnum.firstTime.type,
    );
    // Si es null, asumimos true (es la primera vez)
    return value ?? true;
  }

  @override
  Future<void> setFirstTime() async {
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
