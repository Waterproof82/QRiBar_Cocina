import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qribar_cocina/app/types/errors/network_error.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/features/login/domain/repositories/login_repository.dart';
import 'package:qribar_cocina/features/login/presentation/bloc/login_form_event.dart';
import 'package:qribar_cocina/features/login/presentation/bloc/login_form_state.dart';

final class LoginFormBloc extends Bloc<LoginFormEvent, LoginFormState> {
  final LoginRepository _loginRepository;

  LoginFormBloc({required LoginRepository loginRepository})
    : _loginRepository = loginRepository,
      super(const LoginFormState.initial()) {
    on<EmailChanged>(_onEmailChanged);
    on<LoginSubmitted>(_handleLogin);
  }

  void _onEmailChanged(EmailChanged event, Emitter<LoginFormState> emit) {
    emit(LoginFormState.initial(email: event.email));
  }

  Future<void> _handleLogin(
    LoginSubmitted event,
    Emitter<LoginFormState> emit,
  ) async {
    emit(const LoginFormState.loading());

    try {
      final result = await _loginRepository.loginWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );

      result.when(
        success: (_) {
          emit(
            LoginFormState.authenticated(
              email: event.email,
              sessionRestored: false,
            ),
          );
        },
        failure: (error) {
          emit(LoginFormState.error(error: error, email: event.email));
        },
      );
    } catch (e) {
      final repoErr = RepositoryError.fromDataSourceError(
        NetworkError.fromException(e),
      );
      emit(LoginFormState.error(error: repoErr, email: event.email));
    }
  }
}
