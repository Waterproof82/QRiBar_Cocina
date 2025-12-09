import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qribar_cocina/app/localization/app_language_enum.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit.dart';
import 'package:qribar_cocina/app/localization/widgets/language_dropdown.dart';
import 'package:qribar_cocina/data/data_sources/local/localization_local_data_source.dart';

import '../../../../helpers/pump_app.dart';

// Mock
class MockLocalizationDataSource extends Mock
    implements LocalizationLocalDataSource {}

void main() {
  late MockLocalizationDataSource mockLocalization;
  late LanguageCubit languageCubit;

  setUp(() {
    mockLocalization = MockLocalizationDataSource();

    when(() => mockLocalization.getCachedLocalLanguageCode()).thenReturn('es');
    when(
      () => mockLocalization.cacheLocalLanguageCode(any()),
    ).thenAnswer((_) async {});

    languageCubit = LanguageCubit(localization: mockLocalization);

    // Register in GetIt for the widget that uses getIt<LocalizationLocalDataSource>()
    final getIt = GetIt.instance;
    if (getIt.isRegistered<LocalizationLocalDataSource>()) {
      getIt.unregister<LocalizationLocalDataSource>();
    }
    getIt.registerSingleton<LocalizationLocalDataSource>(mockLocalization);
  });

  tearDown(() {
    languageCubit.close();
    final getIt = GetIt.instance;
    if (getIt.isRegistered<LocalizationLocalDataSource>()) {
      getIt.unregister<LocalizationLocalDataSource>();
    }
  });

  testWidgets('LanguageDropdown muestra y cambia el idioma correctamente', (
    tester,
  ) async {
    await tester.pumpApp(
      const LanguageDropdown(languages: [AppLanguage.en, AppLanguage.es]),
      repositories: [
        RepositoryProvider<LocalizationLocalDataSource>.value(
          value: mockLocalization,
        ),
      ],
      blocs: [BlocProvider<LanguageCubit>.value(value: languageCubit)],
    );

    // Verifica idioma predeterminado
    expect(find.text('Español'), findsOneWidget);

    clearInteractions(mockLocalization);

    // Cambia a inglés
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    verify(() => mockLocalization.cacheLocalLanguageCode('en')).called(2);
    expect(languageCubit.state.localeCode, 'en');
  });
}
