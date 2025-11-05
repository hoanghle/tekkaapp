import 'package:freezed_annotation/freezed_annotation.dart';

part 'attribute_model.g.dart';
part 'attribute_model.freezed.dart';

@freezed
class Attribute with _$Attribute {
  const factory Attribute({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "name") @Default("") String name,
    @JsonKey(name: "is_active") @Default(0) int isActive
 }) = _Attribute;

  factory Attribute.fromJson(Map<String, dynamic> json) => _$AttributeFromJson(json);
}