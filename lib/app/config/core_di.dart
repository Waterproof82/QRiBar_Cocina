// lib/app/config/di_features/core_di.dart

import 'package:firebase_database/firebase_database.dart';
import 'package:get_it/get_it.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit_impl.dart';
import 'package:qribar_cocina/data/adapters/local/first_time_preferences_adapter.dart';
import 'package:qribar_cocina/data/adapters/remote/listener_adapter.dart';
// --- Contratos y DataSources ---
import 'package:qribar_cocina/data/data_sources/local/localization_local_data_source.dart';
import 'package:qribar_cocina/data/data_sources/local/localization_local_datasource_contract.dart';
import 'package:qribar_cocina/data/data_sources/local/preferences_local_datasource_contract.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source_contract.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source_impl.dart';
// ⭐ IMPORTACIÓN NECESARIA: Contrato del Mapper
import 'package:qribar_cocina/data/mappers/domain_event_mapper.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/ports/event_source_port.dart';
import 'package:qribar_cocina/domain/ports/pedido_command_port.dart';
import 'package:qribar_cocina/domain/use_cases/filter_pedidos_for_cocina_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case_impl.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case_impl.dart';
// Adapters (Implementaciones)
import 'package:qribar_cocina/features/app/bloc/adapters/domain_event_dispatcher_adapter.dart';
import 'package:qribar_cocina/features/app/bloc/adapters/event_stream_manager_adapter.dart';
// --- Handlers y Servicios del BLoC (SRP) ---
import 'package:qribar_cocina/features/app/bloc/handlers/categorias_handler.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/domain_event_handler.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/pedidos_handler.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/productos_handler.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc_impl.dart';
// Ports (Contratos)
import 'package:qribar_cocina/features/app/bloc/ports/domain_event_dispatcher_port.dart';
import 'package:qribar_cocina/features/app/bloc/ports/event_stream_manager_port.dart';
// --- Presentación (Blocs/Cubits) y Providers de UI ---
import 'package:qribar_cocina/features/app/providers/navegacion_provider.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_bloc.dart';
// --- Dependencias Inter-Módulos (Solo Contratos) ---
import 'package:qribar_cocina/features/biometric/domain/use_cases/credentials_use_case.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_cubit_impl.dart';
import 'package:qribar_cocina/features/onboarding/domain/ports/first_time_preferences_port.dart';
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
  // 2. ADAPTERS (Implementan Ports del Dominio)
  // =========================================================================

  // ⭐ ISP: El Adapter recibe interfaces segregadas
  // El DataSource compuesto implementa todas las interfaces
  final dataSource = getIt<ListenersRemoteDataSourceContract>();

  final listenerAdapter = ListenerAdapter(
    staticStreams: dataSource, // StaticDataStreamsContract
    dynamicStreams: dataSource, // DynamicDataStreamsContract
    orderCommands: dataSource, // OrderCommandsContract
    lifecycle: dataSource, // DataSourceLifecycleContract
    eventMapper: getIt<DomainEventMapper>(),
  );

  // Registramos el adapter bajo sus dos contratos de dominio (Ports)
  getIt.registerLazySingleton<EventSourcePort>(() => listenerAdapter);
  getIt.registerLazySingleton<PedidoCommandPort>(() => listenerAdapter);

  // Registramos el adapter de preferencias de primera vez
  getIt.registerLazySingleton<FirstTimePreferencesPort>(
    () => FirstTimePreferencesAdapter(
      preferences: getIt<PreferencesLocalDataSourceContract>(),
    ),
  );

  // =========================================================================
  // 3. USE CASES (Dominio / Casos de Uso)
  // =========================================================================

  getIt.registerLazySingleton<FirstTimeUseCase>(
    () => FirstTimeUseCaseImpl(
      preferencesPort: getIt<FirstTimePreferencesPort>(),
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

  // ---------------------------------------------------------------------------
  // 4.1 HANDLERS (SRP: Cada handler tiene una única responsabilidad)
  // ---------------------------------------------------------------------------
  getIt.registerFactory<DomainDataHandler<Product>>(
    () => const ProductosHandler(),
  );

  getIt.registerFactory<DomainDataHandler<CategoriaProducto>>(
    () => const CategoriasHandler(),
  );

  getIt.registerFactory<DomainDataHandler<Pedido>>(
    () => PedidosHandler(filterUseCase: getIt<FilterPedidosForCocinaUseCase>()),
  );

  // ---------------------------------------------------------------------------
  // 4.2 SERVICIOS DEL BLOC (SRP: Gestión de streams y dispatch de eventos)
  // ---------------------------------------------------------------------------
  getIt.registerFactory<EventStreamManagerPort>(
    () => EventStreamManagerAdapter(eventSource: getIt<EventSourcePort>()),
  );

  getIt.registerFactory<DomainEventDispatcherPort>(
    () => DomainEventDispatcherAdapter(
      productosHandler: getIt<DomainDataHandler<Product>>(),
      categoriasHandler: getIt<DomainDataHandler<CategoriaProducto>>(),
      pedidosHandler: getIt<DomainDataHandler<Pedido>>(),
    ),
  );

  // ---------------------------------------------------------------------------
  // 4.3 LISTENER BLOC (DIP: Depende de abstracciones)
  // ---------------------------------------------------------------------------
  getIt.registerLazySingleton<ListenerBloc>(
    () => ListenerBlocImpl(
      streamManager: getIt<EventStreamManagerPort>(),
      eventDispatcher: getIt<DomainEventDispatcherPort>(),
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
      credentialsUseCase: getIt<CredentialsUseCase>(),
      onboardingCubit: getIt<OnboardingCubit>(),
    ),
  );
}
