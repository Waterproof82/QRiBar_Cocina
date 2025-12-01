import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qribar_cocina/app/localization/cubit/language_cubit.dart';
import 'package:qribar_cocina/app/localization/cubit/language_state.dart';
import 'package:qribar_cocina/app/localization/widgets/language_dropdown.dart';
import 'package:qribar_cocina/data/data_sources/local/localization_local_datasource_contract.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_event.dart';
import 'package:qribar_cocina/features/authentication/bloc/auth_state.dart';
import 'package:qribar_cocina/features/biometric/presentation/bloc/biometric_auth_event.dart';
import 'package:qribar_cocina/features/biometric/presentation/bloc/biometric_auth_state.dart';
import 'package:qribar_cocina/features/login/login_screen.dart';
import 'package:qribar_cocina/features/login/presentation/bloc/login_form_event.dart';
import 'package:qribar_cocina/features/login/presentation/bloc/login_form_state.dart';
import 'package:qribar_cocina/features/login/presentation/ui/auth_background.dart';
import 'package:qribar_cocina/features/login/presentation/ui/login_container.dart';
import 'package:qribar_cocina/features/login/presentation/widgets/login_form.dart';

import '../../helpers/pump_app.dart';

// Mocks
class MockLocalizationDataSource extends Mock
    implements LocalizationLocalDataSourceContract {}

class MockLanguageCubit extends MockCubit<LanguageState>
    implements LanguageCubit {}

class MockLoginFormBloc extends MockBloc<LoginFormEvent, LoginFormState> {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> {}

class MockBiometricAuthBloc
    extends MockBloc<BiometricAuthEvent, BiometricAuthState> {}

void main() {
  late MockLocalizationDataSource mockLocalization;
  late MockLanguageCubit mockLanguageCubit;
  late MockLoginFormBloc mockLoginFormBloc;
  late MockAuthBloc mockAuthBloc;
  late MockBiometricAuthBloc mockBiometricAuthBloc;

  setUp(() {
    mockLocalization = MockLocalizationDataSource();
    mockLanguageCubit = MockLanguageCubit();
    mockLoginFormBloc = MockLoginFormBloc();
    mockAuthBloc = MockAuthBloc();
    mockBiometricAuthBloc = MockBiometricAuthBloc();

    // Stub LanguageCubit
    when(() => mockLanguageCubit.state).thenReturn(const LanguageState());

    // Stub LoginFormBloc
    when(
      () => mockLoginFormBloc.state,
    ).thenReturn(const LoginFormState.initial());

    // Stub AuthBloc
    when(
      () => mockAuthBloc.state,
    ).thenReturn(const AuthState.unauthenticated());

    // Stub BiometricAuthBloc
    when(
      () => mockBiometricAuthBloc.state,
    ).thenReturn(const BiometricAuthState.initial());

    // Stub localization
    when(() => mockLocalization.getCachedLocalLanguageCode()).thenReturn('es');
    when(
      () => mockLocalization.cacheLocalLanguageCode(any()),
    ).thenAnswer((_) async {});

    // Register GetIt dependencies
    final getIt = GetIt.instance;
    if (getIt.isRegistered<LocalizationLocalDataSourceContract>()) {
      getIt.unregister<LocalizationLocalDataSourceContract>();
    }
    getIt.registerSingleton<LocalizationLocalDataSourceContract>(
      mockLocalization,
    );
  });

  tearDown(() {
    final getIt = GetIt.instance;
    if (getIt.isRegistered<LocalizationLocalDataSourceContract>()) {
      getIt.unregister<LocalizationLocalDataSourceContract>();
    }
  });

  group('LoginScreen Widget Tests', () {
    testWidgets('LoginScreen renders all expected child widgets', (
      WidgetTester tester,
    ) async {
      await tester.pumpApp(
        const LoginScreen(),
        blocs: [
          BlocProvider<LanguageCubit>.value(value: mockLanguageCubit),
          BlocProvider<Bloc<LoginFormEvent, LoginFormState>>.value(
            value: mockLoginFormBloc,
          ),
          BlocProvider<Bloc<AuthEvent, AuthState>>.value(value: mockAuthBloc),
          BlocProvider<Bloc<BiometricAuthEvent, BiometricAuthState>>.value(
            value: mockBiometricAuthBloc,
          ),
        ],
      );

      expect(find.byType(AuthBackground), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(find.byType(LanguageDropdown), findsOneWidget);
      expect(find.byType(LoginContainer), findsOneWidget);
      expect(find.byType(LoginForm), findsOneWidget);
    });
  });
}
