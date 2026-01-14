import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../home_screen/data/models/house_model.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    @JsonKey(name: '_id') required String id,
    required String email,
    String? passwordHash,
    required String fullName,
    required String status,
    required String createdAt,
    @JsonKey(includeFromJson: false, includeToJson: false)
    HouseModel? selectedHouse,
    String? phone
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}
