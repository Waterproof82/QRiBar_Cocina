// listener_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qribar_cocina/features/app/bloc/listener_event.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';

/// 🛡️ Contrato (Interfaz Abstracta) para el Listener BLoC.
abstract class ListenerBloc extends Bloc<ListenerEvent, ListenerState> {
  ListenerBloc(super.initialState);
}
