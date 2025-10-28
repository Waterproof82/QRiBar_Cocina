import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
// Importamos solo getIt y los contratos de la capa de Presentación
import 'package:qribar_cocina/app/config/di.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit.dart';
// --- Core Modules Imports (Solo Contratos y Clases de Presentación) ---
import 'package:qribar_cocina/features/app/app.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart';
import 'package:qribar_cocina/features/app/providers/navegacion_provider.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_bloc.dart';
import 'package:qribar_cocina/features/biometric/presentation/bloc/biometric_auth_bloc.dart';
import 'package:qribar_cocina/features/login/presentation/bloc/login_form_bloc.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_cubit.dart';

/// El widget final [AppProviders] que solo resuelve y provee estados a la UI.
/// Cumple SRP: Su única responsabilidad es componer el árbol de providers.
final class AppProviders extends StatelessWidget {
  const AppProviders({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 🌐 Global non-Bloc providers (Resueltos del IoC)
        ChangeNotifierProvider(create: (_) => getIt<NavigationProvider>()),
      ],
      // El IoC (getIt) funciona como el único repositorio de dependencias.
      child: MultiBlocProvider(
        /// 🧩 Blocs managing app state
        providers: [
          // Los Blocs/Cubits se RESUELVEN del contenedor, no se CONSTRUYEN manualmente.
          BlocProvider<OnboardingCubit>(
            create: (_) => getIt<OnboardingCubit>(),
          ),

          BlocProvider<ListenerBloc>(create: (_) => getIt<ListenerBloc>()),

          BlocProvider<LanguageCubit>(create: (_) => getIt<LanguageCubit>()),

          BlocProvider<BiometricAuthBloc>(
            create: (_) => getIt<BiometricAuthBloc>(),
          ),

          BlocProvider<LoginFormBloc>(create: (_) => getIt<LoginFormBloc>()),

          // AuthBloc: Sus dependencias de UseCases se resuelven con getIt.
          // Si el AuthBloc se registra como Factory en core_di.dart, se resuelve así:
          BlocProvider<AuthBloc>(create: (_) => getIt<AuthBloc>()),

          // NOTA: Si AuthBloc aún necesita leer otros Blocs del contexto (ListenerBloc, OnboardingCubit),
          // su constructor DEBE haber sido registrado en core_di.dart para leer esas dependencias
          // usando getIt() dentro de su función de registro.
        ],
        child: const App(),
      ),
    );
  }
}
