import 'package:qribar_cocina/data/dtos/modifier/modifier_dto.dart';
import 'package:qribar_cocina/domain/entities/modifier/modifier_entity.dart';

class ModifierMapper {
  /// Convierte un [ModifierDto] en un [ModifierEntity]
  static ModifierEntity fromDto(ModifierDto dto) {
    return ModifierEntity(
      name: dto.name,
      increment: dto.increment,
      mainProduct: dto.mainProduct,
    );
  }

  /// Convierte un [ModifierEntity] en un [ModifierDto]
  static ModifierDto toDto(ModifierEntity entity) {
    return ModifierDto(
      name: entity.name,
      increment: entity.increment,
      mainProduct: entity.mainProduct,
    );
  }
}
