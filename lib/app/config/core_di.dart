// lib/app/config/di_features/core_di.dart

import 'package:firebase_database/firebase_database.dart';
import 'package:get_it/get_it.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit_impl.dart';
// --- Contratos y DataSources ---
import 'package:qribar_cocina/data/data_sources/local/localization_local_data_source.dart';
import 'package:qribar_cocina/data/data_sources/local/localization_local_datasource_contract.dart';
import 'package:qribar_cocina/data/data_sources/local/preferences_local_datasource_contract.dart'; // Contrato de las preferencias
import 'package:qribar_cocina/data/data_sources/remote/listener_remote_data_source.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source_contract.dart';
// --- Repositorios y Casos de Uso (Dominio) ---
import 'package:qribar_cocina/data/repositories/remote/listener_repository.dart';
import 'package:qribar_cocina/data/repositories/remote/listener_repository_impl.dart';
import 'package:qribar_cocina/domain/use_cases/filter_pedidos_for_cocina_use_case.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc_impl.dart';
// --- Presentación (Blocs/Cubits) y Providers de UI ---
import 'package:qribar_cocina/features/app/providers/navegacion_provider.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_bloc.dart';
// --- Dependencias Inter-Módulos (Solo Contratos) ---
import 'package:qribar_cocina/features/biometric/domain/use_cases/authenticate_biometric_use_case.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:qribar_cocina/features/onboarding/domain/usecases/first_time_usecase.dart';

/// Función que registra las dependencias del Módulo Core (general de la aplicación).
void registerCoreModule(GetIt getIt) {
  // =========================================================================
  // 1. DATA SOURCES
  // =========================================================================

  /// Listener Remoto (Firebase)
  getIt.registerLazySingleton<ListenersRemoteDataSourceContract>(
    () => ListenersRemoteDataSource(
      database: getIt<FirebaseDatabase>(), // Inyección de Framework
    ),
  );

  /// Localization Local
  getIt.registerLazySingleton<LocalizationLocalDataSourceContract>(
    () => LocalizationLocalDataSource(
      // Inyección de Contrato de preferencia registrado en registerLowLevelFrameworks
      preferences: getIt<PreferencesLocalDataSourceContract>(),
    ),
  );

  // =========================================================================
  // 2. REPOSITORIES (Dominio)
  // =========================================================================

  /// Listener Repository
  getIt.registerLazySingleton<ListenerRepository>(
    () => ListenerRepositoryImpl(
      database: getIt<FirebaseDatabase>(),
      dataSource: getIt<ListenersRemoteDataSourceContract>(),
    ),
  );

  // =========================================================================
  // 3. USE CASES (Dominio / Casos de Uso)
  // =========================================================================

  /// Caso de Uso de Onboarding
  getIt.registerLazySingleton(
    () => FirstTimeUseCase(
      preferences: getIt<PreferencesLocalDataSourceContract>(),
    ),
  );

  getIt.registerLazySingleton<FilterPedidosForCocinaUseCase>(
    () => FilterPedidosForCocinaUseCaseImpl(),
  );

  // =========================================================================
  // 4. PRESENTATION (BLOCS/CUBITS) y UI Providers
  // =========================================================================

  /// Navigation Provider (ChangeNotifier)
  getIt.registerFactory(() => NavigationProvider());

  /// Onboarding Cubit
  getIt.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(firstTimeUseCase: getIt<FirstTimeUseCase>()),
  );

  /// Listener Bloc
  getIt.registerLazySingleton<ListenerBloc>(
    () => ListenerBlocImpl(repository: getIt<ListenerRepository>()),
  );

  /// Language Cubit
  getIt.registerFactory<LanguageCubit>(
    () => LanguageCubitImpl(getIt<LocalizationLocalDataSourceContract>()),
  );

  /// Auth Bloc (Depende de otros Blocs y Use Cases de otros módulos)
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      // Dependencias resueltas a través de getIt, asegurando la consistencia
      listenerBloc: getIt<ListenerBloc>(),
      authenticateBiometricUseCase: getIt<AuthenticateBiometricUseCase>(),
      onboardingCubit: getIt<OnboardingCubit>(),
    ),
  );
}
