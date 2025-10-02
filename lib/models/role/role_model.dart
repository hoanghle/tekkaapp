import 'package:freezed_annotation/freezed_annotation.dart';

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