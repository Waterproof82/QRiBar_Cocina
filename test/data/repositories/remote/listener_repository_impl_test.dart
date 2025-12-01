import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qribar_cocina/app/enums/estado_pedido_enum.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/data/adapters/remote/listener_adapter.dart';
import 'package:qribar_cocina/data/data_sources/local/id_bar_data_source.dart';
import 'package:qribar_cocina/data/data_sources/remote/contracts/contracts.dart';
import 'package:qribar_cocina/data/mappers/domain_event_mapper.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';
import 'package:qribar_cocina/domain/value_objects/estado_pedido/estado_pedido.dart';

// Mocks
class MockStaticDataStreamsContract extends Mock
    implements StaticDataStreamsContract {}

class MockDynamicDataStreamsContract extends Mock
    implements DynamicDataStreamsContract {}

class MockOrderCommandsContract extends Mock implements OrderCommandsContract {}

class MockDataSourceLifecycleContract extends Mock
    implements DataSourceLifecycleContract {}

class MockDomainEventMapper extends Mock implements DomainEventMapper {}

void main() {
  late MockStaticDataStreamsContract mockStaticStreams;
  late MockDynamicDataStreamsContract mockDynamicStreams;
  late MockOrderCommandsContract mockOrderCommands;
  late MockDataSourceLifecycleContract mockLifecycle;
  late MockDomainEventMapper mockEventMapper;
  late ListenerAdapter adapter;

  setUp(() {
    mockStaticStreams = MockStaticDataStreamsContract();
    mockDynamicStreams = MockDynamicDataStreamsContract();
    mockOrderCommands = MockOrderCommandsContract();
    mockLifecycle = MockDataSourceLifecycleContract();
    mockEventMapper = MockDomainEventMapper();

    IdBarDataSource.instance.setIdBarForTest('test_id');

    // Setup streams vacíos por defecto
    when(
      () => mockStaticStreams.rawProductsStream,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => mockStaticStreams.rawCategoriesStream,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => mockDynamicStreams.rawOrdersStream,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => mockDynamicStreams.rawTablesStream,
    ).thenAnswer((_) => const Stream.empty());

    // Mock dispose para tearDown
    when(() => mockLifecycle.dispose()).thenAnswer((_) async {});

    adapter = ListenerAdapter(
      staticStreams: mockStaticStreams,
      dynamicStreams: mockDynamicStreams,
      orderCommands: mockOrderCommands,
      lifecycle: mockLifecycle,
      eventMapper: mockEventMapper,
    );
  });

  tearDown(() async {
    await adapter.dispose();
  });

  group('initializeListeners', () {
    test(
      'debe inicializar listeners y devolver Result.success cuando idBar existe',
      () async {
        when(
          () => mockLifecycle.initializeListeners(),
        ).thenAnswer((_) async => const Result.success(null));

        final result = await adapter.initializeListeners();

        expect(result, isA<Success<void>>());
        verify(() => mockLifecycle.initializeListeners()).called(1);
      },
    );

    test(
      'debe devolver Result.failure cuando idBar no está inicializado',
      () async {
        IdBarDataSource.instance.clearIdBarForTest();

        final result = await adapter.initializeListeners();

        expect(result, isA<Failure<void>>());
        final failure = result as Failure<void>;
        expect(failure.error, isA<RepositoryError>());
        verifyNever(() => mockLifecycle.initializeListeners());
      },
    );

    test(
      'debe capturar errores del lifecycle y devolver Result.failure',
      () async {
        when(
          () => mockLifecycle.initializeListeners(),
        ).thenThrow(Exception('Error de conexión'));

        final result = await adapter.initializeListeners();

        expect(result, isA<Failure<void>>());
        final failure = result as Failure<void>;
        expect(failure.error, isA<RepositoryError>());
      },
    );
  });

  group('updateEstadoPedido', () {
    test('debe delegar al orderCommands y devolver Result.success', () async {
      when(
        () => mockOrderCommands.updateEstadoPedido(
          mesa: any(named: 'mesa'),
          idPedido: any(named: 'idPedido'),
          nuevoEstado: any(named: 'nuevoEstado'),
        ),
      ).thenAnswer((_) async => const Result.success(null));

      final result = await adapter.updateEstadoPedido(
        idMesa: 'mesa1',
        idPedido: 'pedido123',
        nuevoEstado: const EstadoPedido(EstadoPedidoEnum.pendiente),
      );

      expect(result, isA<Success<void>>());
      verify(
        () => mockOrderCommands.updateEstadoPedido(
          mesa: 'mesa1',
          idPedido: 'pedido123',
          nuevoEstado: 'pendiente',
        ),
      ).called(1);
    });

    test('debe propagar errores del orderCommands', () async {
      when(
        () => mockOrderCommands.updateEstadoPedido(
          mesa: any(named: 'mesa'),
          idPedido: any(named: 'idPedido'),
          nuevoEstado: any(named: 'nuevoEstado'),
        ),
      ).thenAnswer(
        (_) async => const Result.failure(error: RepositoryError.serverError()),
      );

      final result = await adapter.updateEstadoPedido(
        idMesa: 'mesa1',
        idPedido: 'pedido123',
        nuevoEstado: const EstadoPedido(EstadoPedidoEnum.cocinado),
      );

      expect(result, isA<Failure<void>>());
    });
  });

  group('updateEnMarchaPedido', () {
    test('debe delegar al orderCommands con enMarcha=true', () async {
      when(
        () => mockOrderCommands.updateEnMarchaPedido(
          mesa: any(named: 'mesa'),
          idPedido: any(named: 'idPedido'),
          enMarcha: any(named: 'enMarcha'),
        ),
      ).thenAnswer((_) async => const Result.success(null));

      final result = await adapter.updateEnMarchaPedido(
        idMesa: 'mesa1',
        idPedido: 'pedido456',
        enMarcha: true,
      );

      expect(result, isA<Success<void>>());
      verify(
        () => mockOrderCommands.updateEnMarchaPedido(
          mesa: 'mesa1',
          idPedido: 'pedido456',
          enMarcha: true,
        ),
      ).called(1);
    });

    test('debe delegar al orderCommands con enMarcha=false', () async {
      when(
        () => mockOrderCommands.updateEnMarchaPedido(
          mesa: any(named: 'mesa'),
          idPedido: any(named: 'idPedido'),
          enMarcha: any(named: 'enMarcha'),
        ),
      ).thenAnswer((_) async => const Result.success(null));

      final result = await adapter.updateEnMarchaPedido(
        idMesa: 'mesa1',
        idPedido: 'pedido456',
        enMarcha: false,
      );

      expect(result, isA<Success<void>>());
      verify(
        () => mockOrderCommands.updateEnMarchaPedido(
          mesa: 'mesa1',
          idPedido: 'pedido456',
          enMarcha: false,
        ),
      ).called(1);
    });
  });

  group('domainEventsStream', () {
    test('debe exponer un stream de eventos de dominio', () {
      expect(adapter.domainEventsStream, isA<Stream<DomainEvent>>());
    });
  });

  group('dispose', () {
    test('debe llamar a dispose del lifecycle', () async {
      when(() => mockLifecycle.dispose()).thenAnswer((_) async {});

      await adapter.dispose();

      verify(() => mockLifecycle.dispose()).called(1);
    });
  });
}
