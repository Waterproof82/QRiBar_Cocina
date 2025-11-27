import 'package:firebase_core/firebase_core.dart';
// --- Dependencias de Frameworks y Data Sources de Bajo Nivel ---
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:local_auth/local_auth.dart';
import 'package:qribar_cocina/app/config/biometric_di.dart';
import 'package:qribar_cocina/app/config/core_di.dart';
import 'package:qribar_cocina/app/config/login_di.dart';
import 'package:qribar_cocina/data/data_sources/local/id_bar_data_source.dart';
import 'package:qribar_cocina/data/data_sources/local/preferences_local_data_source.dart';
import 'package:qribar_cocina/data/data_sources/local/preferences_local_datasource_contract.dart';
import 'package:qribar_cocina/features/onboarding/domain/usecases/first_time_use_case_impl.dart';
import 'package:qribar_cocina/features/onboarding/domain/usecases/first_time_usecase.dart';
import 'package:qribar_cocina/shared/utils/svg_preloader.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Instancia global de GetIt, el Service Locator para la Inyección de Dependencias.
GetIt getIt = GetIt.instance;

// ----------------------------------------------------------------------
// 1. SETUP DE INFRAESTRUCTURA (SRP: Configuración del entorno)
// Contiene las llamadas a APIs estáticas y configuraciones de la plataforma.
// ----------------------------------------------------------------------

/// Configura la plataforma, Firebase, UI y assets.
Future<void> setupPlatformAndFrameworks() async {
  // Inicialización concurrente de tareas de Frameworks y Plataforma.
  await Future.wait([
    Firebase.initializeApp(),
    initializeDateFormatting('es_ES'),
    WakelockPlus.enable(),
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
    precacheSVGs(),
  ]);

  // Configuración final de UI
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: const [SystemUiOverlay.bottom],
  );
}

// ----------------------------------------------------------------------
// 2. REGISTRO DE DEPENDENCIAS (SRP: Llenar el Contenedor IoC - DIP)
// ----------------------------------------------------------------------

/// Inicializa y registra todas las dependencias de la aplicación en GetIt.
Future<void> registerDependencies() async {
  // Obtener la instancia asíncrona que requiere la capa de datos.
  final SharedPreferences sharedPreferences =
      await SharedPreferences.getInstance();

  // 1. Registro de Frameworks y Data Sources de bajo nivel
  registerLowLevelFrameworks(sharedPreferences);

  // 2. Registro de Módulos funcionales
  registerCoreModule(getIt);
  registerLoginModule(getIt);
  registerBiometricModule(getIt);
}

/// Registra las instancias de las librerías base (Frameworks) y sus Data Sources directos.
void registerLowLevelFrameworks(SharedPreferences sharedPreferences) {
  // 1. REGISTRO DE FRAMEWORKS PUROS
  getIt.registerLazySingleton<FirebaseDatabase>(
    () => FirebaseDatabase.instance,
  );
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  getIt.registerLazySingleton<LocalAuthentication>(() => LocalAuthentication());
  getIt.registerLazySingleton<IdBarDataSource>(() => IdBarDataSource.instance);

  // 2. REGISTRO DE SHARED PREFERENCES Y SU CONTRATO
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // Contrato de DataSource local: cumple DIP inyectando la instancia registrada.
  getIt.registerLazySingleton<PreferencesLocalDataSourceContract>(
    () => Preferences(sharedPreferences: getIt<SharedPreferences>()),
  );

  getIt.registerLazySingleton<FirstTimeUseCase>(
    () => FirstTimeUseCaseImpl(
      preferences: getIt<PreferencesLocalDataSourceContract>(),
    ),
  );
}
