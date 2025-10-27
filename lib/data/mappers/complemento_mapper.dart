import 'package:qribar_cocina/data/dtos/complemento/complemento_dto.dart';
import 'package:qribar_cocina/domain/entities/complemento/complemento_entity.dart';

class ComplementoMapper {
  ComplementoMapper._(); // Evita instanciación

  // DTO -> Entity
  static ComplementoEntity fromDto(ComplementoDto dto) {
    return ComplementoEntity(
      activo: dto.activo,
      incremento: dto.incremento,
      id: dto.id,
      nombre: dto.nombre,
    );
  }

  // Entity -> DTO
  static ComplementoDto toDto(ComplementoEntity entity) {
    return ComplementoDto(
      activo: entity.activo,
      incremento: entity.incremento,
      id: entity.id,
      nombre: entity.nombre,
    );
  }
}
