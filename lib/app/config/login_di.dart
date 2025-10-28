// lib/app/config/di_features/login_di.dart

import 'package:get_it/get_it.dart';
// --- Data Sources ---
import 'package:qribar_cocina/data/data_sources/local/id_bar_data_source.dart';
import 'package:qribar_cocina/features/login/data/data_sources/remote/auth_remote_data_source_contract.dart';
import 'package:qribar_cocina/features/login/data/data_sources/remote/auth_remote_data_source_impl.dart';
// --- Repositorios y Dominio ---
import 'package:qribar_cocina/features/login/data/repositories/login_repository_impl.dart';
import 'package:qribar_cocina/features/login/domain/repositories/login_repository_contract.dart';
import 'package:qribar_cocina/features/login/domain/use_cases/login_use_case.dart';
import 'package:qribar_cocina/features/login/domain/use_cases/login_use_case_impl.dart';
// --- Presentation (Blocs/Cubits) ---
import 'package:qribar_cocina/features/login/presentation/bloc/login_form_bloc.dart';

/// Función que registra las dependencias específicas del Módulo de Login.
void registerLoginModule(GetIt getIt) {
  // =========================================================================
  // 1. DATA SOURCES
  // =========================================================================

  /// Data Source Remoto para Autenticación
  // Se registra como LazySingleton para instanciarse solo al ser solicitada.
  getIt.registerLazySingleton<AuthRemoteDataSourceContract>(
    () => AuthRemoteDataSourceImpl(),
    // Nota: Si AuthRemoteDataSourceImpl usara Firebase Auth,
    // su dependencia de Firebase se resolvería con getIt() aquí.
  );

  // =========================================================================
  // 2. REPOSITORIES (Dominio)
  // =========================================================================

  /// Repositorio de Login
  getIt.registerLazySingleton<LoginRepositoryContract>(
    () => LoginRepositoryImpl(
      // Inyección del Contrato de Remote Data Source
      getIt<AuthRemoteDataSourceContract>(),
      // Inyeccón de la Instancia de Local Data Source (IdBarDataSource es singleton de bajo nivel)
      getIt<IdBarDataSource>(),
    ),
  );

  // =========================================================================
  // 3. USE CASES (Dominio)
  // =========================================================================

  /// Caso de Uso de Login
  // Se registra como LazySingleton ya que su instancia no debería cambiar.
  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCaseImpl(
      // Inyección del Contrato del Repositorio
      getIt<LoginRepositoryContract>(),
    ),
  );

  // =========================================================================
  // 4. PRESENTATION (BLOCS/CUBITS)
  // =========================================================================

  /// Bloc para manejar el estado del formulario de Login
  // Se registra como Factory, ya que los Blocs/Cubits deben ser instancias nuevas
  // en cada uso o para la capa de Presentación.
  getIt.registerFactory<LoginFormBloc>(
    () => LoginFormBloc(loginUseCase: getIt<LoginUseCase>()),
  );
}
