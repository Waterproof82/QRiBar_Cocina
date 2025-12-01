// lib/app/config/di_features/core_di.dart

import 'package:firebase_database/firebase_database.dart';
import 'package:get_it/get_it.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit_impl.dart';
// --- Contratos y DataSources ---
import 'package:qribar_cocina/data/data_sources/local/localization_local_data_source.dart';
import 'package:qribar_cocina/data/data_sources/local/localization_local_datasource_contract.dart';
import 'package:qribar_cocina/data/data_sources/local/preferences_local_datasource_contract.dart';
import 'package:qribar_cocina/data/data_sources/remote/listener_remote_data_source_impl.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source_contract.dart';
// ⭐ IMPORTACIÓN NECESARIA: Contrato del Mapper
import 'package:qribar_cocina/data/mappers/domain_event_mapper.dart';
import 'package:qribar_cocina/data/repositories/remote/listener_repository_impl.dart';
import 'package:qribar_cocina/domain/ports/event_source_port.dart';
import 'package:qribar_cocina/domain/ports/pedido_command_port.dart';
import 'package:qribar_cocina/domain/use_cases/filter_pedidos_for_cocina_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case_impl.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case_impl.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc_impl.dart';
// --- Presentación (Blocs/Cubits) y Providers de UI ---
import 'package:qribar_cocina/features/app/providers/navegacion_provider.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_bloc.dart';
// --- Dependencias Inter-Módulos (Solo Contratos) ---
import 'package:qribar_cocina/features/biometric/domain/use_cases/authenticate_biometric_use_case.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_cubit_impl.dart';
import 'package:qribar_cocina/features/onboarding/domain/usecases/first_time_use_case_impl.dart';
import 'package:qribar_cocina/features/onboarding/domain/usecases/first_time_usecase.dart';

/// Función que registra las dependencias del Módulo Core (general de la aplicación).
void registerCoreModule(GetIt getIt) {
  // =========================================================================
  // 1. DATA SOURCES
  // =========================================================================

  /// Listener Remoto (Firebase) - Implementación concreta
  getIt.registerLazySingleton<ListenersRemoteDataSourceContract>(
    () => ListenersRemoteDataSourceImpl(database: getIt<FirebaseDatabase>()),
  );

  /// Localization Local
  getIt.registerLazySingleton<LocalizationLocalDataSourceContract>(
    () => LocalizationLocalDataSource(
      preferences: getIt<PreferencesLocalDataSourceContract>(),
    ),
  );

  // =========================================================================
  // 1.5. MAPPERS
  // =========================================================================

  /// Domain Event Mapper
  getIt.registerLazySingleton<DomainEventMapper>(() => DomainEventMapperImpl());

  // =========================================================================
  // 2. REPOSITORIES (Dominio - Agregación de Puertos)
  // =========================================================================

  // ⭐ ISP: El Repository recibe interfaces segregadas
  // El DataSource compuesto implementa todas las interfaces
  final dataSource = getIt<ListenersRemoteDataSourceContract>();

  final listenerRepositoryImpl = ListenerRepositoryImpl(
    staticStreams: dataSource, // StaticDataStreamsContract
    dynamicStreams: dataSource, // DynamicDataStreamsContract
    orderCommands: dataSource, // OrderCommandsContract
    lifecycle: dataSource, // DataSourceLifecycleContract
    eventMapper: getIt<DomainEventMapper>(),
  );

  // Registramos la implementación bajo sus dos contratos de dominio
  getIt.registerLazySingleton<EventSourcePort>(() => listenerRepositoryImpl);
  getIt.registerLazySingleton<PedidoCommandPort>(() => listenerRepositoryImpl);

  // =========================================================================
  // 3. USE CASES (Dominio / Casos de Uso)
  // =========================================================================

  getIt.registerLazySingleton(
    () => FirstTimeUseCaseImpl(
      preferences: getIt<PreferencesLocalDataSourceContract>(),
    ),
  );

  getIt.registerLazySingleton<FilterPedidosForCocinaUseCase>(
    () => FilterPedidosForCocinaUseCaseImpl(),
  );

  getIt.registerLazySingleton<UpdatePedidoEstadoUseCase>(
    () =>
        UpdatePedidoEstadoUseCaseImpl(commandPort: getIt<PedidoCommandPort>()),
  );

  getIt.registerLazySingleton<UpdateEnMarchaPedidoUseCase>(
    () => UpdateEnMarchaPedidoUseCaseImpl(
      commandPort: getIt<PedidoCommandPort>(),
    ),
  );
  // =========================================================================
  // 4. PRESENTATION (BLOCS/CUBITS) and UI Providers
  // =========================================================================

  getIt.registerFactory(() => NavigationProvider());

  getIt.registerFactory<OnboardingCubit>(
    () => OnboardingCubitImpl(firstTimeUseCase: getIt<FirstTimeUseCase>()),
  );

  getIt.registerLazySingleton<ListenerBloc>(
    () => ListenerBlocImpl(
      eventSource: getIt<EventSourcePort>(),
      filterPedidosUseCase: getIt<FilterPedidosForCocinaUseCase>(),
      updateEstadoUseCase: getIt<UpdatePedidoEstadoUseCase>(),
      updateEnMarchaUseCase: getIt<UpdateEnMarchaPedidoUseCase>(),
    ),
  );

  getIt.registerFactory<LanguageCubit>(
    () => LanguageCubitImpl(getIt<LocalizationLocalDataSourceContract>()),
  );

  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      listenerBloc: getIt<ListenerBloc>(),
      authenticateBiometricUseCase: getIt<AuthenticateBiometricUseCase>(),
      onboardingCubit: getIt<OnboardingCubit>(),
    ),
  );
}
