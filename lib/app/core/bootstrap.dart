import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:qribar_cocina/app/config/di.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';

/// A [BlocObserver] which observes all [Bloc] state changes.
class AppBlocObserver extends BlocObserver {
  /// Creates an instance of [AppBlocObserver].
  const AppBlocObserver();

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    // log('onChange(${bloc.runtimeType}, $change)');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    log('onError(${bloc.runtimeType}, $error, $stackTrace)');
    super.onError(bloc, error, stackTrace);
  }
}

/// Bootstraps the application.
// Tu función bootstrap, ubicada típicamente en lib/main.dart o lib/app/bootstrap.dart

Future<Result<void>> bootstrap(FutureOr<Widget> Function() builder) async {
  // 1. Manejo de Errores de Framework (SRP)
  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
  };

  // 2. Binding (Obligatorio para llamadas nativas)
  WidgetsFlutterBinding.ensureInitialized();

  // 3. Configuración de la capa de Presentación (Bloc Observer)
  Bloc.observer = const AppBlocObserver();

  try {
    // 4. INICIALIZACIÓN DE DEPENDENCIAS Y PLATAFORMA (DI)
    // Se ejecuta en dos pasos para mantener el SRP y la testabilidad:

    // A. Setup del Entorno: Inicializa Firebase, Wakelock, Assets, etc.
    // Esta función maneja el código de infraestructura de bajo nivel.
    await setupPlatformAndFrameworks();

    // B. Registro de Dependencias: Inicializa SharedPreferences y registra
    // todos los Repositorios, UseCases y Blocs en getIt.
    await registerDependencies();

    runApp(await builder());

    return const Result.success(null);
  } catch (e, stackTrace) {
    // Manejo robusto de errores de inicialización
    log('Error during app bootstrap: $e', stackTrace: stackTrace);
    return Result.failure(
      error: RepositoryError.fromDataSourceError(NetworkError.fromException(e)),
    );
  }
}
