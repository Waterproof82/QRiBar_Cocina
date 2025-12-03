import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qribar_cocina/app/enums/estado_pedido_enum.dart';
import 'package:qribar_cocina/app/types/repository_error.dart';
import 'package:qribar_cocina/app/types/result.dart';
import 'package:qribar_cocina/data/data_sources/local/id_bar_reader.dart';
import 'package:qribar_cocina/data/data_sources/remote/listeners_remote_data_source.dart';
import 'package:qribar_cocina/data/mappers/domain_event_mapper.dart';
import 'package:qribar_cocina/data/repositories/remote/listener_repository_impl.dart';
import 'package:qribar_cocina/domain/events/domain_events.dart';
import 'package:qribar_cocina/domain/value_objects/estado_pedido/estado_pedido.dart';

// Mocks
class MockStaticDataStreams extends Mock implements StaticDataStreams {}

class MockDynamicDataStreams extends Mock implements DynamicDataStreams {}

class MockOrderCommands extends Mock implements OrderCommands {}

class MockDataSourceLifecycle extends Mock implements DataSourceLifecycle {}

class MockDomainEventMapper extends Mock implements DomainEventMapper {}

class MockIdBarReader extends Mock implements IdBarReader {}

void main() {
  late MockStaticDataStreams mockStaticStreams;
  late MockDynamicDataStreams mockDynamicStreams;
  late MockOrderCommands mockOrderCommands;
  late MockDataSourceLifecycle mockLifecycle;
  late MockDomainEventMapper mockEventMapper;
  late MockIdBarReader mockIdBarReader;
  late ListenerRepositoryImpl repository;

  setUp(() {
    mockStaticStreams = MockStaticDataStreams();
    mockDynamicStreams = MockDynamicDataStreams();
    mockOrderCommands = MockOrderCommands();
    mockLifecycle = MockDataSourceLifecycle();
    mockEventMapper = MockDomainEventMapper();
    mockIdBarReader = MockIdBarReader();

    // Default: idBar is set
    when(() => mockIdBarReader.hasIdBar).thenReturn(true);
    when(() => mockIdBarReader.idBar).thenReturn('test_id');

    // Setup empty streams by default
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

    // Mock dispose for tearDown
    when(() => mockLifecycle.dispose()).thenAnswer((_) async {});

    repository = ListenerRepositoryImpl(
      staticStreams: mockStaticStreams,
      dynamicStreams: mockDynamicStreams,
      orderCommands: mockOrderCommands,
      lifecycle: mockLifecycle,
      eventMapper: mockEventMapper,
      idBarReader: mockIdBarReader,
    );
  });

  tearDown(() async {
    await repository.dispose();
  });

  group('initializeListeners', () {
    test(
      'should initialize listeners and return Result.success when idBar exists',
      () async {
        when(
          () => mockLifecycle.initializeListeners(),
        ).thenAnswer((_) async => const Result.success(null));

        final result = await repository.initializeListeners();

        expect(result, isA<Success<void>>());
        verify(() => mockLifecycle.initializeListeners()).called(1);
      },
    );

    test(
      'should return Result.failure when idBar is not initialized',
      () async {
        // Configure mock to simulate no idBar
        when(() => mockIdBarReader.hasIdBar).thenReturn(false);

        // Create repository with the updated mock
        final repoWithoutIdBar = ListenerRepositoryImpl(
          staticStreams: mockStaticStreams,
          dynamicStreams: mockDynamicStreams,
          orderCommands: mockOrderCommands,
          lifecycle: mockLifecycle,
          eventMapper: mockEventMapper,
          idBarReader: mockIdBarReader,
        );

        final result = await repoWithoutIdBar.initializeListeners();

        expect(result, isA<Failure<void>>());
        final failure = result as Failure<void>;
        expect(failure.error, isA<RepositoryError>());
        verifyNever(() => mockLifecycle.initializeListeners());

        // Cleanup
        await repoWithoutIdBar.dispose();
      },
    );

    test('should catch lifecycle errors and return Result.failure', () async {
      when(
        () => mockLifecycle.initializeListeners(),
      ).thenThrow(Exception('Connection error'));

      final result = await repository.initializeListeners();

      expect(result, isA<Failure<void>>());
      final failure = result as Failure<void>;
      expect(failure.error, isA<RepositoryError>());
    });
  });

  group('updateEstadoPedido', () {
    test(
      'should delegate to orderCommands and return Result.success',
      () async {
        when(
          () => mockOrderCommands.updateEstadoPedido(
            mesa: any(named: 'mesa'),
            idPedido: any(named: 'idPedido'),
            nuevoEstado: any(named: 'nuevoEstado'),
          ),
        ).thenAnswer((_) async => const Result.success(null));

        final result = await repository.updateEstadoPedido(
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
      },
    );

    test('should propagate errors from orderCommands', () async {
      when(
        () => mockOrderCommands.updateEstadoPedido(
          mesa: any(named: 'mesa'),
          idPedido: any(named: 'idPedido'),
          nuevoEstado: any(named: 'nuevoEstado'),
        ),
      ).thenAnswer(
        (_) async => const Result.failure(error: RepositoryError.serverError()),
      );

      final result = await repository.updateEstadoPedido(
        idMesa: 'mesa1',
        idPedido: 'pedido123',
        nuevoEstado: const EstadoPedido(EstadoPedidoEnum.cocinado),
      );

      expect(result, isA<Failure<void>>());
    });
  });

  group('updateEnMarchaPedido', () {
    test('should delegate to orderCommands with enMarcha=true', () async {
      when(
        () => mockOrderCommands.updateEnMarchaPedido(
          mesa: any(named: 'mesa'),
          idPedido: any(named: 'idPedido'),
          enMarcha: any(named: 'enMarcha'),
        ),
      ).thenAnswer((_) async => const Result.success(null));

      final result = await repository.updateEnMarchaPedido(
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

    test('should delegate to orderCommands with enMarcha=false', () async {
      when(
        () => mockOrderCommands.updateEnMarchaPedido(
          mesa: any(named: 'mesa'),
          idPedido: any(named: 'idPedido'),
          enMarcha: any(named: 'enMarcha'),
        ),
      ).thenAnswer((_) async => const Result.success(null));

      final result = await repository.updateEnMarchaPedido(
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
    test('should expose a stream of domain events', () {
      expect(repository.domainEventsStream, isA<Stream<DomainEvent>>());
    });
  });

  group('dispose', () {
    test('should call dispose on lifecycle', () async {
      when(() => mockLifecycle.dispose()).thenAnswer((_) async {});

      await repository.dispose();

      verify(() => mockLifecycle.dispose()).called(1);
    });
  });
}
