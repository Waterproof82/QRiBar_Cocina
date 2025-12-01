import 'package:flutter_test/flutter_test.dart';
import 'package:qribar_cocina/domain/entities/linea_pedido/linea_pedido.dart';
import 'package:qribar_cocina/domain/entities/pedido/pedido.dart';
import 'package:qribar_cocina/domain/value_objects/modifier/modifier.dart';

void main() {
  group('Pedido', () {
    test(
      'constructor debe crear correctamente un Pedido con datos requeridos',
      () {
        final pedido = Pedido(
          id: 'ped_001',
          numPedido: 101,
          mesa: '5A',
          fechaHora: DateTime(2025, 6, 25, 12, 30),
          lineas: const [],
        );

        expect(pedido.id, 'ped_001');
        expect(pedido.numPedido, 101);
        expect(pedido.mesa, '5A');
        expect(pedido.fechaHora, DateTime(2025, 6, 25, 12, 30));
        expect(pedido.lineas, isEmpty);
      },
    );

    test(
      'envio getter debe retornar cocina si alguna línea es para cocina',
      () {
        final pedido = Pedido(
          id: 'ped_001',
          numPedido: 101,
          mesa: '5A',
          fechaHora: DateTime(2025, 6, 25, 12, 30),
          lineas: const [
            LineaPedido(
              id: 'linea_1',
              productoId: 'prod_001',
              nombreProducto: 'Hamburguesa',
              cantidad: 2,
              precioUnitario: 10.0,
              estado: 'pendiente',
              modifiers: [],
              envio: 'cocina',
            ),
            LineaPedido(
              id: 'linea_2',
              productoId: 'prod_002',
              nombreProducto: 'Refresco',
              cantidad: 1,
              precioUnitario: 3.0,
              estado: 'pendiente',
              modifiers: [],
            ),
          ],
        );

        expect(pedido.envio, 'cocina');
      },
    );

    test(
      'envio getter debe retornar barra si ninguna línea es para cocina',
      () {
        final pedido = Pedido(
          id: 'ped_001',
          numPedido: 101,
          mesa: '5A',
          fechaHora: DateTime(2025, 6, 25, 12, 30),
          lineas: const [
            LineaPedido(
              id: 'linea_1',
              productoId: 'prod_001',
              nombreProducto: 'Refresco',
              cantidad: 1,
              precioUnitario: 3.0,
              estado: 'pendiente',
              modifiers: [],
            ),
          ],
        );

        expect(pedido.envio, 'barra');
      },
    );

    test(
      'enMarcha getter debe retornar true si alguna línea está en marcha',
      () {
        final pedido = Pedido(
          id: 'ped_001',
          numPedido: 101,
          mesa: '5A',
          fechaHora: DateTime(2025, 6, 25, 12, 30),
          lineas: const [
            LineaPedido(
              id: 'linea_1',
              productoId: 'prod_001',
              nombreProducto: 'Hamburguesa',
              cantidad: 2,
              precioUnitario: 10.0,
              estado: 'pendiente',
              modifiers: [],
              enMarcha: true,
            ),
            LineaPedido(
              id: 'linea_2',
              productoId: 'prod_002',
              nombreProducto: 'Refresco',
              cantidad: 1,
              precioUnitario: 3.0,
              estado: 'pendiente',
              modifiers: [],
            ),
          ],
        );

        expect(pedido.enMarcha, isTrue);
      },
    );

    test('lineasCocina getter debe filtrar solo líneas de cocina', () {
      final pedido = Pedido(
        id: 'ped_001',
        numPedido: 101,
        mesa: '5A',
        fechaHora: DateTime(2025, 6, 25, 12, 30),
        lineas: const [
          LineaPedido(
            id: 'linea_1',
            productoId: 'prod_001',
            nombreProducto: 'Hamburguesa',
            cantidad: 2,
            precioUnitario: 10.0,
            estado: 'pendiente',
            modifiers: [],
            envio: 'cocina',
          ),
          LineaPedido(
            id: 'linea_2',
            productoId: 'prod_002',
            nombreProducto: 'Refresco',
            cantidad: 1,
            precioUnitario: 3.0,
            estado: 'pendiente',
            modifiers: [],
          ),
        ],
      );

      expect(pedido.lineasCocina.length, 1);
      expect(pedido.lineasCocina.first.nombreProducto, 'Hamburguesa');
    });

    test(
      'todasEnMarcha getter debe retornar true solo si todas las líneas están en marcha',
      () {
        final pedidoTodas = Pedido(
          id: 'ped_001',
          numPedido: 101,
          mesa: '5A',
          fechaHora: DateTime(2025, 6, 25, 12, 30),
          lineas: const [
            LineaPedido(
              id: 'linea_1',
              productoId: 'prod_001',
              nombreProducto: 'Hamburguesa',
              cantidad: 2,
              precioUnitario: 10.0,
              estado: 'pendiente',
              modifiers: [],
              enMarcha: true,
            ),
            LineaPedido(
              id: 'linea_2',
              productoId: 'prod_002',
              nombreProducto: 'Refresco',
              cantidad: 1,
              precioUnitario: 3.0,
              estado: 'pendiente',
              modifiers: [],
              enMarcha: true,
            ),
          ],
        );

        expect(pedidoTodas.todasEnMarcha, isTrue);

        final pedidoParcial = Pedido(
          id: 'ped_002',
          numPedido: 102,
          mesa: '5B',
          fechaHora: DateTime(2025, 6, 25, 12, 30),
          lineas: const [
            LineaPedido(
              id: 'linea_1',
              productoId: 'prod_001',
              nombreProducto: 'Hamburguesa',
              cantidad: 2,
              precioUnitario: 10.0,
              estado: 'pendiente',
              modifiers: [],
              enMarcha: true,
            ),
            LineaPedido(
              id: 'linea_2',
              productoId: 'prod_002',
              nombreProducto: 'Refresco',
              cantidad: 1,
              precioUnitario: 3.0,
              estado: 'pendiente',
              modifiers: [],
            ),
          ],
        );

        expect(pedidoParcial.todasEnMarcha, isFalse);
      },
    );

    test('totalLineas getter debe retornar la cantidad de líneas', () {
      final pedido = Pedido(
        id: 'ped_001',
        numPedido: 101,
        mesa: '5A',
        fechaHora: DateTime(2025, 6, 25, 12, 30),
        lineas: const [
          LineaPedido(
            id: 'linea_1',
            productoId: 'prod_001',
            nombreProducto: 'Hamburguesa',
            cantidad: 2,
            precioUnitario: 10.0,
            estado: 'pendiente',
            modifiers: [],
          ),
          LineaPedido(
            id: 'linea_2',
            productoId: 'prod_002',
            nombreProducto: 'Refresco',
            cantidad: 1,
            precioUnitario: 3.0,
            estado: 'pendiente',
            modifiers: [],
          ),
        ],
      );

      expect(pedido.totalLineas, 2);
    });

    test('lineasEnMarcha getter debe contar líneas en marcha', () {
      final pedido = Pedido(
        id: 'ped_001',
        numPedido: 101,
        mesa: '5A',
        fechaHora: DateTime(2025, 6, 25, 12, 30),
        lineas: const [
          LineaPedido(
            id: 'linea_1',
            productoId: 'prod_001',
            nombreProducto: 'Hamburguesa',
            cantidad: 2,
            precioUnitario: 10.0,
            estado: 'pendiente',
            modifiers: [],
            enMarcha: true,
          ),
          LineaPedido(
            id: 'linea_2',
            productoId: 'prod_002',
            nombreProducto: 'Refresco',
            cantidad: 1,
            precioUnitario: 3.0,
            estado: 'pendiente',
            modifiers: [],
          ),
          LineaPedido(
            id: 'linea_3',
            productoId: 'prod_003',
            nombreProducto: 'Pizza',
            cantidad: 1,
            precioUnitario: 15.0,
            estado: 'pendiente',
            modifiers: [],
            enMarcha: true,
          ),
        ],
      );

      expect(pedido.lineasEnMarcha, 2);
    });

    test('LineaPedido debe soportar modifiers', () {
      const linea = LineaPedido(
        id: 'linea_1',
        productoId: 'prod_001',
        nombreProducto: 'Hamburguesa',
        cantidad: 2,
        precioUnitario: 10.0,
        estado: 'pendiente',
        modifiers: [
          Modifier(
            name: 'Extra queso',
            increment: 1.5,
            mainProductId: 'prod_001',
          ),
        ],
        nota: 'Sin cebolla',
      );

      expect(linea.modifiers.length, 1);
      expect(linea.modifiers.first.name, 'Extra queso');
      expect(linea.nota, 'Sin cebolla');
    });
  });
}
