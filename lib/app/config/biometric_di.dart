// lib/app/config/di_features/biometric_di.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:local_auth/local_auth.dart';
// --- Data Sources ---
import 'package:qribar_cocina/features/biometric/data/data_sources/local/biometric_auth_data_source.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/biometric_auth_data_source_impl.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/secure_credential_storage_data_source.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/secure_credential_storage_data_source_impl.dart';
// --- Repositorios y Dominio ---
import 'package:qribar_cocina/features/biometric/data/repositories/biometric_auth_repository_impl.dart';
import 'package:qribar_cocina/features/biometric/domain/repositories/biometric_auth_repository.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/authenticate_biometric_use_case.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/authenticate_biometric_use_case_impl.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/clear_biometric_credentials_use_case.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/clear_biometric_credentials_use_case_impl.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/save_biometric_credentials_use_case.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/save_biometric_credentials_use_case_impl.dart';
// --- Presentación (Blocs/Cubits) ---
import 'package:qribar_cocina/features/biometric/presentation/bloc/biometric_auth_bloc.dart';
// --- Dependencias Inter-Módulos (Solo Contratos) ---
import 'package:qribar_cocina/features/login/domain/use_cases/login_use_case.dart';

/// Función que registra las dependencias específicas del Módulo de Autenticación Biométrica.
void registerBiometricModule(GetIt getIt) {
  // =========================================================================
  // 1. DATA SOURCES
  // =========================================================================

  /// Data Source de Almacenamiento Seguro (Secure Storage)
  getIt.registerLazySingleton<SecureCredentialStorageDataSource>(
    () => SecureCredentialStorageDataSourceImpl(
      // Inyección del Framework registrado en di.dart
      secureStorage: getIt<FlutterSecureStorage>(),
    ),
  );

  /// Data Source de Autenticación Biométrica (Local Auth)
  getIt.registerLazySingleton<BiometricAuthDataSource>(
    () => BiometricAuthDataSourceImpl(
      // Inyección del Framework registrado en di.dart
      auth: getIt<LocalAuthentication>(),
    ),
  );

  // =========================================================================
  // 2. REPOSITORY (Dominio)
  // =========================================================================

  /// Repositorio de Autenticación Biométrica
  getIt.registerLazySingleton<BiometricAuthRepository>(
    () => BiometricAuthRepositoryImpl(
      biometricDataSource: getIt<BiometricAuthDataSource>(),
      secureStorageDataSource: getIt<SecureCredentialStorageDataSource>(),
      // Dependencia inter-módulo: Usa un Caso de Uso del Módulo Login.
      loginUseCase: getIt<LoginUseCase>(),
    ),
  );

  // =========================================================================
  // 3. USE CASES (Dominio)
  // =========================================================================
  // Se registran como Factories ya que suelen ser unidades de trabajo independientes.

  getIt.registerFactory<AuthenticateBiometricUseCase>(
    () => AuthenticateWithBiometricsUseCaseImpl(
      repository: getIt<BiometricAuthRepository>(),
    ),
  );

  getIt.registerFactory<SaveBiometricCredentialsUseCase>(
    () => SaveBiometricCredentialsUseCaseImpl(
      repository: getIt<BiometricAuthRepository>(),
    ),
  );

  getIt.registerFactory<ClearBiometricCredentialsUseCase>(
    () => ClearBiometricCredentialsUseCaseImpl(
      repository: getIt<BiometricAuthRepository>(),
    ),
  );

  // =========================================================================
  // 4. PRESENTATION (BLOCS/CUBITS)
  // =========================================================================

  /// Bloc de Autenticación Biométrica
  getIt.registerFactory<BiometricAuthBloc>(
    () => BiometricAuthBloc(
      // Inyección de los Casos de Uso del Dominio
      authenticateUseCase: getIt<AuthenticateBiometricUseCase>(),
      saveCredentialsUseCase: getIt<SaveBiometricCredentialsUseCase>(),
      clearCredentialsUseCase: getIt<ClearBiometricCredentialsUseCase>(),
    ),
  );
}
