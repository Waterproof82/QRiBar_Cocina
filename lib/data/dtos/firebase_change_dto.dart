// data/dtos/firebase_change_dto.dart

import 'package:freezed_annotation/freezed_annotation.dart';

part 'firebase_change_dto.freezed.dart';

enum FirebaseChangeType { childadded, childchanged, childremoved }

@freezed
abstract class FirebaseChangeDto with _$FirebaseChangeDto {
  const factory FirebaseChangeDto({
    required FirebaseChangeType type,
    required String key,
    required Map<String, dynamic>? data,
    required String collectionPath,
  }) = _FirebaseChangeDto;
}
