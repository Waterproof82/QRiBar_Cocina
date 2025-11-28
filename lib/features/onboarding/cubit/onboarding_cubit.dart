import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qribar_cocina/features/onboarding/cubit/onboarding_state.dart';

/// 🛡️ Contrato (Interfaz Abstracta) para el Onboarding Cubit.
///
/// Define las operaciones que debe exponer cualquier implementación
/// del cubit de onboarding.
abstract class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(super.initialState);

  /// Retorna `true` si es la primera vez que el usuario abre la app.
  Future<bool> isFirstTime();

  /// Marca el onboarding como completado.
  Future<void> setFirstTime();

  /// Resetea el estado de onboarding (llamado en logout).
  Future<void> resetOnLogout();
}
