import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';

part 'user_model.g.dart';
part 'user_model.freezed.dart';

@freezed
class User with _$User {
  @JsonSerializable(explicitToJson: true)
  const factory User({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "username") @Default("") String username,
    @JsonKey(name: "email") @Default("") String email,
    @JsonKey(name: "phoneNumber") @Default("") String phoneNumber,
    @JsonKey(name: "address") @Default("") String address,
    @JsonKey(name: "gender") @Default(1) int gender,
    @JsonKey(
      name: "roleId",
      fromJson: userRoleFromJson,
      toJson: userRoleToJson,
    )
    @Default(UserRole.customer)
    UserRole role,
    @JsonKey(name: "isActive") @Default(0) int isActive,
    @JsonKey(name: "verified") @Default(0) int verified,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

UserRole userRoleFromJson(int roleId) => UserRoleX.fromId(roleId);
int userRoleToJson(UserRole role) => role.id;