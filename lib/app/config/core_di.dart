// lib/app/config/di_features/core_di.dart

import 'package:firebase_database/firebase_database.dart';
import 'package:get_it/get_it.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit_impl.dart';
// --- Contracts and DataSources ---
import 'package:qribar_cocina/data/data_sources/local/localization_local_data_source.dart';
import 'package:qribar_cocina/data/data_sources/local/localization_local_data_source_impl.dart';
import 'package:qribar_cocina/data/data_sources/local/preferences_local_data_source.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source_impl.dart';
// ⭐ REQUIRED IMPORT: Mapper Contract
import 'package:qribar_cocina/data/mappers/domain_event_mapper.dart';
import 'package:qribar_cocina/data/repositories/local/first_time_preferences_repository_impl.dart';
import 'package:qribar_cocina/data/repositories/remote/listener_repository_impl.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/repositories/event_source_repository.dart';
import 'package:qribar_cocina/domain/repositories/pedido_command_repository.dart';
import 'package:qribar_cocina/domain/use_cases/filter_pedidos_for_cocina_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case_impl.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case_impl.dart';
// Adapters (Implementations)
import 'package:qribar_cocina/features/app/bloc/adapters/domain_event_dispatcher_adapter.dart';
import 'package:qribar_cocina/features/app/bloc/adapters/event_stream_manager_adapter.dart';
// --- Handlers and BLoC Services (SRP) ---
import 'package:qribar_cocina/features/app/bloc/handlers/categorias_handler.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/domain_event_handler.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/pedidos_handler.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/productos_handler.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc_impl.dart';
// Ports (Contracts)
import 'package:qribar_cocina/features/app/bloc/ports/domain_event_dispatcher_port.dart';
import 'package:qribar_cocina/features/app/bloc/ports/event_stream_manager_port.dart';
// --- Presentation (Blocs/Cubits) and UI Providers ---
import 'package:qribar_cocina/features/app/providers/navegacion_provider.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_bloc.dart';
// --- Inter-Module Dependencies (Contracts Only) ---
import 'package:qribar_cocina/features/biometric/domain/use_cases/credentials_use_case.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_cubit_impl.dart';
import 'package:qribar_cocina/features/onboarding/domain/repositories/first_time_preferences_repository.dart';
import 'package:qribar_cocina/features/onboarding/domain/use_cases/first_time_use_case.dart';
import 'package:qribar_cocina/features/onboarding/domain/use_cases/first_time_use_case_impl.dart';

/// Function that registers Core Module dependencies (general application).
void registerCoreModule(GetIt getIt) {
  // =========================================================================
  // 1. DATA SOURCES
  // =========================================================================

  /// Remote Listener (Firebase) - Concrete implementation
  getIt.registerLazySingleton<ListenersRemoteDataSource>(
    () => ListenersRemoteDataSourceImpl(database: getIt<FirebaseDatabase>()),
  );

  /// Localization Local
  getIt.registerLazySingleton<LocalizationLocalDataSource>(
    () => LocalizationLocalDataSourceImpl(
      preferences: getIt<PreferencesLocalDataSource>(),
    ),
  );

  // =========================================================================
  // 1.5. MAPPERS
  // =========================================================================

  /// Domain Event Mapper
  getIt.registerLazySingleton<DomainEventMapper>(() => DomainEventMapperImpl());

  // =========================================================================
  // 2. REPOSITORIES (Implement Domain Contracts)
  // =========================================================================

  // ⭐ ISP: The Repository receives segregated interfaces
  // The composite DataSource implements all interfaces
  final dataSource = getIt<ListenersRemoteDataSource>();

  final listenerRepository = ListenerRepositoryImpl(
    staticStreams: dataSource, // StaticDataStreams
    dynamicStreams: dataSource, // DynamicDataStreams
    orderCommands: dataSource, // OrderCommands
    lifecycle: dataSource, // DataSourceLifecycle
    eventMapper: getIt<DomainEventMapper>(),
  );

  // Register the repository under its two domain contracts
  getIt.registerLazySingleton<EventSourceRepository>(() => listenerRepository);
  getIt.registerLazySingleton<PedidoCommandRepository>(
    () => listenerRepository,
  );

  // Register the first-time preferences repository
  getIt.registerLazySingleton<FirstTimePreferencesRepository>(
    () => FirstTimePreferencesRepositoryImpl(
      preferences: getIt<PreferencesLocalDataSource>(),
    ),
  );

  // =========================================================================
  // 3. USE CASES (Domain / Use Cases)
  // =========================================================================

  getIt.registerLazySingleton<FirstTimeUseCase>(
    () => FirstTimeUseCaseImpl(
      preferencesRepository: getIt<FirstTimePreferencesRepository>(),
    ),
  );

  getIt.registerLazySingleton<FilterPedidosForCocinaUseCase>(
    () => FilterPedidosForCocinaUseCaseImpl(),
  );

  getIt.registerLazySingleton<UpdatePedidoEstadoUseCase>(
    () => UpdatePedidoEstadoUseCaseImpl(
      commandRepository: getIt<PedidoCommandRepository>(),
    ),
  );

  getIt.registerLazySingleton<UpdateEnMarchaPedidoUseCase>(
    () => UpdateEnMarchaPedidoUseCaseImpl(
      commandRepository: getIt<PedidoCommandRepository>(),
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
  // 4.2 BLOC SERVICES (SRP: Stream management and event dispatch)
  // ---------------------------------------------------------------------------
  getIt.registerFactory<EventStreamManagerPort>(
    () =>
        EventStreamManagerAdapter(eventSource: getIt<EventSourceRepository>()),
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
    () => LanguageCubitImpl(getIt<LocalizationLocalDataSource>()),
  );

  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      listenerBloc: getIt<ListenerBloc>(),
      credentialsUseCase: getIt<CredentialsUseCase>(),
      onboardingCubit: getIt<OnboardingCubit>(),
    ),
  );
}
