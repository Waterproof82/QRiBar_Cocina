// app/localization/cubit/language_cubit.dart
//
// ✅ REFACTORIZADO: Clase final, usa converters (SRP, DIP)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qribar_cocina/app/localization/cubit/language_state.dart';
import 'package:qribar_cocina/app/types/errors/converters/exception_converter.dart';
import 'package:qribar_cocina/app/types/errors/converters/network_to_repo_converter.dart';
import 'package:qribar_cocina/data/data_sources/local/localization_local_data_source.dart';

/// 🌐 Cubit para gestionar el estado del idioma de la aplicación.
///
/// Responsabilidad ÚNICA (SRP): Gestionar el estado del idioma.
/// La conversión de errores se delega a converters inyectados (DIP).
final class LanguageCubit extends Cubit<LanguageState> {
  /// Creates an instance of [LanguageCubit].
  ///
  /// Initializes the Cubit with the cached language code from [_localization].
  LanguageCubit({
    required LocalizationLocalDataSource localization,
    ExceptionConverter? exceptionConverter,
    NetworkToRepoConverter? repoConverter,
  }) : _localization = localization,
       _exceptionConverter = exceptionConverter ?? const ExceptionConverter(),
       _repoConverter = repoConverter ?? const NetworkToRepoConverter(),
       super(
         LanguageState(localeCode: localization.getCachedLocalLanguageCode()),
       );

  final LocalizationLocalDataSource _localization;
  final ExceptionConverter _exceptionConverter;
  final NetworkToRepoConverter _repoConverter;

  /// Fetches the current language code from the local data source
  /// and emits a new [LanguageState].
  void fetchLanguage() {
    try {
      emit(
        LanguageState(localeCode: _localization.getCachedLocalLanguageCode()),
      );
    } catch (e) {
      emit(
        LanguageState.error(
          error: _repoConverter.convert(_exceptionConverter.convert(e)),
        ),
      );
    }
  }

  /// Provides the current [Locale] based on the Cubit's state.
  Locale get locale => Locale(
    state.maybeWhen(
      // Normal state callback (unnamed constructor)
      (localeCode) => localeCode,
      // Error state callback
      error: (error, localeCode) => localeCode,
      // Fallback just in case
      orElse: () => 'es',
    ),
  );

  /// Changes the application's language to the given [localeCode].
  ///
  /// If the [localeCode] is already the current one, no action is taken.
  /// Otherwise, it caches the new language code locally and emits
  /// a new [LanguageState].
  Future<void> changeLanguage(String localeCode) async {
    final current = state.maybeWhen(
      // Normal state callback
      (currentLocale) => currentLocale,
      // Error state callback
      error: (_, errorLocale) => errorLocale,
      // Fallback seguro
      orElse: () => 'es',
    );

    if (localeCode == current) return;

    try {
      await _localization.cacheLocalLanguageCode(localeCode);
      emit(LanguageState(localeCode: localeCode));
    } catch (e) {
      emit(
        LanguageState.error(
          error: _repoConverter.convert(_exceptionConverter.convert(e)),
        ),
      );
    }
  }
}
