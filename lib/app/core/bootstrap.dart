import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:qribar_cocina/app/config/di.dart';
import 'package:qribar_cocina/app/config/env.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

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
    // Report BLoC errors to Sentry with additional context
    Sentry.captureException(
      error,
      stackTrace: stackTrace,
      withScope: (scope) {
        scope.setTag('bloc', bloc.runtimeType.toString());
        scope.setContexts('bloc_info', {
          'bloc_type': bloc.runtimeType.toString(),
          'bloc_state': bloc.state.runtimeType.toString(),
        });
      },
    );
    super.onError(bloc, error, stackTrace);
  }
}

/// Bootstraps the application.
// Tu función bootstrap, ubicada típicamente en lib/main.dart o lib/app/bootstrap.dart

Future<Result<void>> bootstrap(FutureOr<Widget> Function() builder) async {
  // 1. Manejo de Errores de Framework (SRP)
  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
    // Report Flutter framework errors to Sentry
    Sentry.captureException(details.exception, stackTrace: details.stack);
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

    // 5. Initialize Sentry and run the app
    // Validate environment configuration
    final isSentryEnabled = EnvironmentValidator.isSentryConfigured;
    if (!isSentryEnabled) {
      log('⚠️ Sentry DSN not configured. Error tracking is disabled.');
      log('   Set SENTRY_DSN in your .env file to enable error tracking.');
    }

    await SentryFlutter.init(
      (options) {
        // Use validated DSN from environment
        options.dsn = isSentryEnabled ? Env.sentryDsn : '';
        // Set environment from .env file (development, staging, production)
        options.environment = Env.environment.value;
        // Enable performance monitoring (lower in production to reduce costs)
        options.tracesSampleRate = Env.isProduction ? 0.2 : 1.0;
        // Enable profiling for performance insights
        options.profilesSampleRate = Env.isProduction ? 0.2 : 1.0;
        // Capture failed HTTP requests
        options.enableAutoPerformanceTracing = true;
        // Debug mode (disable in production)
        options.debug = Env.isDevelopment;
        // Send default PII (like user IP) - adjust based on privacy needs
        options.sendDefaultPii = false;
        // Set the app release version
        options.release = 'qribar_cocina@1.6.1+1';
      },
      appRunner: () => runApp(
        SentryWidget(
          child: FutureBuilder(
            future: Future.value(builder()),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return snapshot.data!;
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    return const Result.success(null);
  } catch (e, stackTrace) {
    // Manejo robusto de errores de inicialización
    log('Error during app bootstrap: $e', stackTrace: stackTrace);
    // Report initialization errors to Sentry
    await Sentry.captureException(e, stackTrace: stackTrace);
    return Result.failure(
      error: RepositoryError.fromDataSourceError(NetworkError.fromException(e)),
    );
  }
}
