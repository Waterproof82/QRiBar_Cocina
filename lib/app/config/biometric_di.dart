// lib/app/config/di_features/biometric_di.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:local_auth/local_auth.dart';
// --- Adapters ---
import 'package:qribar_cocina/features/biometric/data/adapters/biometric_auth_adapter.dart';
import 'package:qribar_cocina/features/biometric/data/adapters/credential_storage_adapter.dart';
// --- Data Sources ---
import 'package:qribar_cocina/features/biometric/data/data_sources/local/biometric_auth_data_source.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/biometric_auth_data_source_impl.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/secure_credential_storage_data_source.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/secure_credential_storage_data_source_impl.dart';
// --- Ports ---
import 'package:qribar_cocina/features/biometric/domain/ports/biometric_auth_port.dart';
import 'package:qribar_cocina/features/biometric/domain/ports/credential_storage_port.dart';
// --- Use Cases ---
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
      secureStorage: getIt<FlutterSecureStorage>(),
    ),
  );

  /// Data Source de Autenticación Biométrica (Local Auth)
  getIt.registerLazySingleton<BiometricAuthDataSource>(
    () => BiometricAuthDataSourceImpl(auth: getIt<LocalAuthentication>()),
  );

  // =========================================================================
  // 2. ADAPTERS (Implementan Ports del Dominio) - ISP Segregados
  // =========================================================================

  /// 💾 Adapter de Almacenamiento de Credenciales
  getIt.registerLazySingleton<CredentialStoragePort>(
    () => CredentialStorageAdapter(
      secureStorageDataSource: getIt<SecureCredentialStorageDataSource>(),
    ),
  );

  /// 🔐 Adapter de Autenticación Biométrica
  getIt.registerLazySingleton<BiometricAuthPort>(
    () => BiometricAuthAdapter(
      biometricDataSource: getIt<BiometricAuthDataSource>(),
      credentialStorage: getIt<CredentialStoragePort>(),
      loginUseCase: getIt<LoginUseCase>(),
    ),
  );

  // =========================================================================
  // 3. USE CASES (Dominio)
  // =========================================================================

  getIt.registerFactory<AuthenticateBiometricUseCase>(
    () => AuthenticateWithBiometricsUseCaseImpl(
      biometricAuthPort: getIt<BiometricAuthPort>(),
      credentialStoragePort: getIt<CredentialStoragePort>(),
    ),
  );

  getIt.registerFactory<SaveBiometricCredentialsUseCase>(
    () => SaveBiometricCredentialsUseCaseImpl(
      credentialStoragePort: getIt<CredentialStoragePort>(),
    ),
  );

  getIt.registerFactory<ClearBiometricCredentialsUseCase>(
    () => ClearBiometricCredentialsUseCaseImpl(
      credentialStoragePort: getIt<CredentialStoragePort>(),
    ),
  );

  // =========================================================================
  // 4. PRESENTATION (BLOCS/CUBITS)
  // =========================================================================

  /// Bloc de Autenticación Biométrica
  getIt.registerFactory<BiometricAuthBloc>(
    () => BiometricAuthBloc(
      authenticateUseCase: getIt<AuthenticateBiometricUseCase>(),
      saveCredentialsUseCase: getIt<SaveBiometricCredentialsUseCase>(),
      clearCredentialsUseCase: getIt<ClearBiometricCredentialsUseCase>(),
    ),
  );
}
