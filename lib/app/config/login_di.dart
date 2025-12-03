// lib/app/config/login_di.dart

import 'package:get_it/get_it.dart';
// --- Data Sources ---
import 'package:qribar_cocina/data/data_sources/local/id_bar_data_source.dart';
import 'package:qribar_cocina/features/login/data/data_sources/remote/auth_remote_data_source.dart';
import 'package:qribar_cocina/features/login/data/data_sources/remote/auth_remote_data_source_impl.dart';
// --- Repositories ---
import 'package:qribar_cocina/features/login/data/repositories/login_repository_impl.dart';
import 'package:qribar_cocina/features/login/domain/repositories/login_repository.dart';
// --- Use Cases ---
import 'package:qribar_cocina/features/login/domain/use_cases/login_user_use_case.dart';
import 'package:qribar_cocina/features/login/domain/use_cases/login_user_use_case_impl.dart';
// --- Presentation (Blocs/Cubits) ---
import 'package:qribar_cocina/features/login/presentation/bloc/login_form_bloc.dart';

/// Función que registra las dependencias específicas del Módulo de Login.
void registerLoginModule(GetIt getIt) {
  // =========================================================================
  // 1. DATA SOURCES
  // =========================================================================

  /// Data Source Remoto para Autenticación
  // Se registra como LazySingleton para instanciarse solo al ser solicitada.
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    AuthRemoteDataSourceImpl.new,
  );

  // =========================================================================
  // 2. REPOSITORIES (Implementan contratos del Dominio)
  // =========================================================================

  /// Repository de Login
  getIt.registerLazySingleton<LoginRepository>(
    () => LoginRepositoryImpl(
      getIt<AuthRemoteDataSource>(),
      getIt<IdBarDataSource>(),
    ),
  );

  // =========================================================================
  // 3. USE CASES (Dominio)
  // =========================================================================

  /// Caso de Uso de Login
  // Se registra como LazySingleton ya que su instancia no debería cambiar.
  getIt.registerLazySingleton<LoginUserUseCase>(
    () => LoginUserUseCaseImpl(getIt<LoginRepository>()),
  );

  // =========================================================================
  // 4. PRESENTATION (BLOCS/CUBITS)
  // =========================================================================

  /// Bloc para manejar el estado del formulario de Login
  // Se registra como Factory, ya que los Blocs/Cubits deben ser instancias nuevas
  // en cada uso o para la capa de Presentación.
  getIt.registerFactory<LoginFormBloc>(
    () => LoginFormBloc(loginUserUseCase: getIt<LoginUserUseCase>()),
  );
}
