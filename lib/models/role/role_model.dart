import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';

part 'role_model.g.dart';
part 'role_model.freezed.dart';

@freezed
class Role with _$Role {
  const factory Role({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "name") @Default("") String name
  }) = _Role;

  factory Role.fromJson(Map<String, dynamic> json) => _$RoleFromJson(json);
}

extension RoleX on Role {
  UserRole get userRole => UserRoleX.fromId(id);
}