import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/domain/entities/categoria/categoria_producto.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/entities/product/product.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';
import 'package:qribar_cocina/domain/use_cases/update_en_marcha_pedido_use_case.dart';
import 'package:qribar_cocina/domain/use_cases/update_pedido_estado_use_case.dart';
import 'package:qribar_cocina/features/app/bloc/handlers/domain_event_handler.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc.dart';
import 'package:qribar_cocina/features/app/bloc/listener_bloc_impl.dart';
import 'package:qribar_cocina/features/app/bloc/listener_event.dart';
import 'package:qribar_cocina/features/app/bloc/listener_state.dart';
import 'package:qribar_cocina/features/app/bloc/services/domain_event_dispatcher_port.dart';
import 'package:qribar_cocina/features/app/bloc/services/event_stream_manager_port.dart';

// =============================================================================
// MOCKS (ISP: Cada mock implementa solo una interfaz abstracta)
// =============================================================================

class MockEventStreamManagerPort extends Mock
    implements EventStreamManagerPort {}

class MockDomainEventDispatcherPort extends Mock
    implements DomainEventDispatcherPort {}

class MockUpdatePedidoEstadoUseCase extends Mock
    implements UpdatePedidoEstadoUseCase {}

class MockUpdateEnMarchaPedidoUseCase extends Mock
    implements UpdateEnMarchaPedidoUseCase {}

class MockProductosHandler extends Mock implements DomainDataHandler<Product> {}

class MockCategoriasHandler extends Mock
    implements DomainDataHandler<CategoriaProducto> {}

class MockPedidosHandler extends Mock implements DomainDataHandler<Pedido> {}

// Fallback values para mocktail
class FakeDomainEvent extends Fake implements DomainEvent {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeDomainEvent());
    registerFallbackValue(const ListenerState.initial());
  });

  late MockEventStreamManagerPort mockStreamManager;
  late MockDomainEventDispatcherPort mockEventDispatcher;
  late MockUpdatePedidoEstadoUseCase mockUpdateEstadoUseCase;
  late MockUpdateEnMarchaPedidoUseCase mockUpdateEnMarchaUseCase;
  late ListenerBloc bloc;

  setUp(() {
    mockStreamManager = MockEventStreamManagerPort();
    mockEventDispatcher = MockDomainEventDispatcherPort();
    mockUpdateEstadoUseCase = MockUpdatePedidoEstadoUseCase();
    mockUpdateEnMarchaUseCase = MockUpdateEnMarchaPedidoUseCase();

    // Stub por defecto: éxito
    when(
      () => mockStreamManager.startListening(
        onEvent: any(named: 'onEvent'),
        onError: any(named: 'onError'),
      ),
    ).thenAnswer((_) async => const Result.success(null));

    when(() => mockStreamManager.stopListening()).thenAnswer((_) async {});
    when(() => mockStreamManager.dispose()).thenAnswer((_) async {});

    when(
      () => mockUpdateEstadoUseCase.execute(
        idPedido: any(named: 'idPedido'),
        idMesa: any(named: 'idMesa'),
        nuevoEstadoRaw: any(named: 'nuevoEstadoRaw'),
      ),
    ).thenAnswer((_) async => const Result.success(null));

    when(
      () => mockUpdateEnMarchaUseCase.execute(
        idPedido: any(named: 'idPedido'),
        idMesa: any(named: 'idMesa'),
        enMarcha: any(named: 'enMarcha'),
      ),
    ).thenAnswer((_) async => const Result.success(null));

    bloc = ListenerBlocImpl(
      streamManager: mockStreamManager,
      eventDispatcher: mockEventDispatcher,
      updateEstadoUseCase: mockUpdateEstadoUseCase,
      updateEnMarchaUseCase: mockUpdateEnMarchaUseCase,
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  // ===========================================================================
  // TESTS BÁSICOS
  // ===========================================================================

  test('Estado inicial es ListenerState.initial', () {
    expect(bloc.state, equals(const ListenerState.initial()));
  });

  // ===========================================================================
  // TESTS DE START/STOP LISTENING
  // ===========================================================================

  blocTest<ListenerBloc, ListenerState>(
    'emite [loading, data] cuando startListening es exitoso',
    build: () => bloc,
    act: (bloc) => bloc.add(const ListenerEvent.startListening()),
    expect: () => [const ListenerState.loading(), const ListenerState.data()],
    verify: (_) {
      verify(
        () => mockStreamManager.startListening(
          onEvent: any(named: 'onEvent'),
          onError: any(named: 'onError'),
        ),
      ).called(1);
    },
  );

  blocTest<ListenerBloc, ListenerState>(
    'emite [loading, error] cuando startListening falla',
    build: () {
      when(
        () => mockStreamManager.startListening(
          onEvent: any(named: 'onEvent'),
          onError: any(named: 'onError'),
        ),
      ).thenAnswer(
        (_) async => const Result.failure(error: RepositoryError.badRequest()),
      );
      return bloc;
    },
    act: (bloc) => bloc.add(const ListenerEvent.startListening()),
    expect: () => [
      const ListenerState.loading(),
      isA<ListenerState>().having(
        (s) => s.maybeMap(error: (state) => state.error, orElse: () => null),
        'error',
        isNotNull,
      ),
    ],
  );

  blocTest<ListenerBloc, ListenerState>(
    'emite [initial] cuando stopListening es invocado',
    build: () => bloc,
    seed: () => const ListenerState.data(),
    act: (bloc) => bloc.add(const ListenerEvent.stopListening()),
    expect: () => [const ListenerState.initial()],
    verify: (_) {
      verify(() => mockStreamManager.stopListening()).called(1);
    },
  );

  // ===========================================================================
  // TESTS DE UPDATE ESTADO PEDIDO
  // ===========================================================================

  blocTest<ListenerBloc, ListenerState>(
    'invoca updateEstadoPedido UseCase y no emite estado si es éxito',
    build: () => bloc,
    act: (bloc) {
      bloc.add(
        const ListenerEvent.updateEstadoPedido(
          idMesa: 'mesa1',
          idPedido: 'pedido1',
          nuevoEstado: 'listo',
        ),
      );
    },
    expect: () => [],
    verify: (_) {
      verify(
        () => mockUpdateEstadoUseCase.execute(
          idMesa: 'mesa1',
          idPedido: 'pedido1',
          nuevoEstadoRaw: 'listo',
        ),
      ).called(1);
    },
  );

  blocTest<ListenerBloc, ListenerState>(
    'emite error cuando updateEstadoPedido falla',
    build: () {
      when(
        () => mockUpdateEstadoUseCase.execute(
          idPedido: any(named: 'idPedido'),
          idMesa: any(named: 'idMesa'),
          nuevoEstadoRaw: any(named: 'nuevoEstadoRaw'),
        ),
      ).thenAnswer(
        (_) async => const Result.failure(error: RepositoryError.badRequest()),
      );
      return bloc;
    },
    act: (bloc) {
      bloc.add(
        const ListenerEvent.updateEstadoPedido(
          idMesa: 'mesa1',
          idPedido: 'pedido1',
          nuevoEstado: 'listo',
        ),
      );
    },
    expect: () => [
      isA<ListenerState>().having(
        (s) => s.maybeMap(error: (state) => state.error, orElse: () => null),
        'error',
        isNotNull,
      ),
    ],
  );

  // ===========================================================================
  // TESTS DE UPDATE EN MARCHA PEDIDO
  // ===========================================================================

  blocTest<ListenerBloc, ListenerState>(
    'invoca updateEnMarchaPedido UseCase y no emite estado si es éxito',
    build: () => bloc,
    act: (bloc) {
      bloc.add(
        const ListenerEvent.updateEnMarchaPedido(
          idMesa: 'mesa1',
          idPedido: 'pedido1',
          enMarcha: true,
        ),
      );
    },
    expect: () => [],
    verify: (_) {
      verify(
        () => mockUpdateEnMarchaUseCase.execute(
          idMesa: 'mesa1',
          idPedido: 'pedido1',
          enMarcha: true,
        ),
      ).called(1);
    },
  );

  blocTest<ListenerBloc, ListenerState>(
    'emite error cuando updateEnMarchaPedido falla',
    build: () {
      when(
        () => mockUpdateEnMarchaUseCase.execute(
          idPedido: any(named: 'idPedido'),
          idMesa: any(named: 'idMesa'),
          enMarcha: any(named: 'enMarcha'),
        ),
      ).thenAnswer(
        (_) async => const Result.failure(error: RepositoryError.badRequest()),
      );
      return bloc;
    },
    act: (bloc) {
      bloc.add(
        const ListenerEvent.updateEnMarchaPedido(
          idMesa: 'mesa1',
          idPedido: 'pedido1',
          enMarcha: true,
        ),
      );
    },
    expect: () => [
      isA<ListenerState>().having(
        (s) => s.maybeMap(error: (state) => state.error, orElse: () => null),
        'error',
        isNotNull,
      ),
    ],
  );

  // ===========================================================================
  // TESTS DE STREAM ERROR
  // ===========================================================================

  blocTest<ListenerBloc, ListenerState>(
    'emite error cuando streamError es recibido',
    build: () => bloc,
    act: (bloc) {
      bloc.add(const ListenerEvent.streamError(RepositoryError.badRequest()));
    },
    expect: () => [
      isA<ListenerState>().having(
        (s) => s.maybeMap(error: (state) => state.error, orElse: () => null),
        'error',
        isNotNull,
      ),
    ],
  );

  // ===========================================================================
  // TESTS DE DOMAIN EVENT DISPATCH
  // ===========================================================================

  blocTest<ListenerBloc, ListenerState>(
    'despacha DomainEvent a través del DomainEventDispatcher',
    seed: () => const ListenerState.data(),
    build: () {
      when(
        () => mockEventDispatcher.dispatch(any(), any()),
      ).thenReturn(const DataListenerState());
      return bloc;
    },
    act: (bloc) {
      bloc.add(
        const ListenerEvent.domainEventReceived(
          ProductosRecibidos(productos: []),
        ),
      );
    },
    verify: (_) {
      verify(
        () => mockEventDispatcher.dispatch(
          any(that: isA<ProductosRecibidos>()),
          any(),
        ),
      ).called(1);
    },
  );
}
