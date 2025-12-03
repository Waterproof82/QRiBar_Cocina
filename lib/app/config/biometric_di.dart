// lib/app/config/biometric_di.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:local_auth/local_auth.dart';
// --- Data Sources ---
import 'package:qribar_cocina/features/biometric/data/data_sources/local/biometric_auth_data_source.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/biometric_auth_data_source_impl.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/secure_credential_storage_data_source.dart';
import 'package:qribar_cocina/features/biometric/data/data_sources/local/secure_credential_storage_data_source_impl.dart';
// --- Repositories ---
import 'package:qribar_cocina/features/biometric/data/repositories/biometric_auth_repository_impl.dart';
import 'package:qribar_cocina/features/biometric/data/repositories/credential_storage_repository_impl.dart';
import 'package:qribar_cocina/features/biometric/domain/repositories/biometric_auth_repository.dart';
import 'package:qribar_cocina/features/biometric/domain/repositories/credential_storage_repository.dart';
// --- Use Cases ---
import 'package:qribar_cocina/features/biometric/domain/use_cases/authenticate_biometric_use_case.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/authenticate_biometric_use_case_impl.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/credentials_use_case.dart';
import 'package:qribar_cocina/features/biometric/domain/use_cases/credentials_use_case_impl.dart';
// --- Presentation (Blocs/Cubits) ---
import 'package:qribar_cocina/features/biometric/presentation/bloc/biometric_auth_bloc.dart';
// --- Inter-Module Dependencies (Contracts Only) ---
import 'package:qribar_cocina/features/login/domain/use_cases/login_user_use_case.dart';

/// Registers dependencies for the Biometric Authentication Module.
void registerBiometricModule(GetIt getIt) {
  // =========================================================================
  // 1. DATA SOURCES
  // =========================================================================

  /// Secure Storage Data Source
  getIt.registerLazySingleton<SecureCredentialStorageDataSource>(
    () => SecureCredentialStorageDataSourceImpl(
      secureStorage: getIt<FlutterSecureStorage>(),
    ),
  );

  /// Biometric Authentication Data Source (Local Auth)
  getIt.registerLazySingleton<BiometricAuthDataSource>(
    () => BiometricAuthDataSourceImpl(auth: getIt<LocalAuthentication>()),
  );

  // =========================================================================
  // 2. REPOSITORIES (Implement Domain Contracts) - ISP Segregated
  // =========================================================================

  /// 💾 Credential Storage Repository
  getIt.registerLazySingleton<CredentialStorageRepository>(
    () => CredentialStorageRepositoryImpl(
      secureStorageDataSource: getIt<SecureCredentialStorageDataSource>(),
    ),
  );

  /// 🔐 Biometric Authentication Repository
  getIt.registerLazySingleton<BiometricAuthRepository>(
    () => BiometricAuthRepositoryImpl(
      biometricDataSource: getIt<BiometricAuthDataSource>(),
      credentialStorage: getIt<CredentialStorageRepository>(),
      loginUserUseCase: getIt<LoginUserUseCase>(),
    ),
  );

  // =========================================================================
  // 3. USE CASES (Domain)
  // =========================================================================

  getIt.registerFactory<AuthenticateBiometricUseCase>(
    () => AuthenticateBiometricUseCaseImpl(
      biometricAuthRepository: getIt<BiometricAuthRepository>(),
    ),
  );

  getIt.registerFactory<CredentialsUseCase>(
    () => CredentialsUseCaseImpl(
      credentialStorageRepository: getIt<CredentialStorageRepository>(),
    ),
  );

  // =========================================================================
  // 4. PRESENTATION (BLOCS/CUBITS)
  // =========================================================================

  /// Biometric Authentication Bloc
  getIt.registerFactory<BiometricAuthBloc>(
    () => BiometricAuthBloc(
      authenticateUseCase: getIt<AuthenticateBiometricUseCase>(),
      credentialsUseCase: getIt<CredentialsUseCase>(),
    ),
  );
}
