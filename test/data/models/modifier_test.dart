import 'package:flutter_test/flutter_test.dart';
import 'package:qribar_cocina/data/dtos/modifier/modifier_dto.dart';
import 'package:qribar_cocina/domain/value_objects/modifier/modifier.dart';

void main() {
  group('ModifierDto', () {
    test(
      'constructor debe crear correctamente un ModifierDto con datos requeridos',
      () {
        const modifier = ModifierDto(
          name: 'Extra queso',
          increment: 1.5,
          mainProduct: 'Pizza Margarita',
        );

        expect(modifier.name, 'Extra queso');
        expect(modifier.increment, 1.5);
        expect(modifier.mainProduct, 'Pizza Margarita');
      },
    );

    test('constructor debe permitir mainProduct null', () {
      const modifier = ModifierDto(name: 'Sin cebolla', increment: 0.0);

      expect(modifier.name, 'Sin cebolla');
      expect(modifier.increment, 0.0);
      expect(modifier.mainProduct, isNull);
    });

    test('fromJson debe deserializar correctamente', () {
      final json = {
        'name': 'Extra queso',
        'increment': 1.5,
        'mainProduct': 'Pizza Margarita',
      };

      final modifier = ModifierDto.fromJson(json);
      expect(modifier.name, 'Extra queso');
      expect(modifier.increment, 1.5);
      expect(modifier.mainProduct, 'Pizza Margarita');
    });

    test('toJson debe serializar correctamente', () {
      const modifier = ModifierDto(
        name: 'Extra salsa',
        increment: 2.0,
        mainProduct: 'Taco',
      );

      final json = modifier.toJson();
      expect(json['name'], 'Extra salsa');
      expect(json['increment'], 2.0);
      expect(json['mainProduct'], 'Taco');
    });

    test('toDomain debe convertir a Modifier correctamente', () {
      const dto = ModifierDto(
        name: 'Extra queso',
        increment: 1.5,
        mainProduct: 'Pizza Margarita',
      );

      final domain = dto.toDomain();
      expect(domain, isA<Modifier>());
      expect(domain.name, 'Extra queso');
      expect(domain.increment, 1.5);
      expect(domain.mainProductId, 'Pizza Margarita');
    });

    test('toDomain con mainProduct null debe usar string vacío', () {
      const dto = ModifierDto(name: 'Sin cebolla', increment: 0.0);

      final domain = dto.toDomain();
      expect(domain.mainProductId, '');
    });
  });
}
