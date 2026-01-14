import 'package:freezed_annotation/freezed_annotation.dart';

part 'house_model.freezed.dart';
part 'house_model.g.dart';

@freezed
class HouseModel with _$HouseModel {
  const factory HouseModel({
    @JsonKey(name: '_id') required String id,
    String? ownerId,
    required String name,
    required String address,
    required String mapId,
    String? createdAt,
  }) = _HouseModel;

  factory HouseModel.fromJson(Map<String, dynamic> json) =>
      _$HouseModelFromJson(json);
}
