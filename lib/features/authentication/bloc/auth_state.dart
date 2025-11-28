import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';

part 'auth_state.freezed.dart';

@freezed
sealed class AuthState with _$AuthState {
  /// Estado inicial antes de verificar nada
  const factory AuthState.initial() = _Initial;

  /// Usuario logueado y operativo
  const factory AuthState.authenticated() = _Authenticated;

  /// ⭐ NUEVO ESTADO: Usuario no logueado (o tras hacer logout)
  const factory AuthState.unauthenticated() = _Unauthenticated;

  /// Flujos intermedios
  const factory AuthState.biometricSetupRequired({
    required String email,
    required String password,
  }) = _BiometricSetupRequired;

  const factory AuthState.onboardingRequired({
    required String email,
    required String password,
  }) = _OnboardingRequired;

  /// Estado de error
  const factory AuthState.error({required RepositoryError error}) = _Error;
}
