import 'package:freezed_annotation/freezed_annotation.dart';
import '../attribute/attribute_model.dart';

part 'category_model.g.dart';
part 'category_model.freezed.dart';

@freezed
class Category with _$Category {
  const factory Category({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "name") @Default("") String name,
    @JsonKey(name: "amount") @Default(0) int amount,
    @JsonKey(name:"parent_id") int? parentId,
    @JsonKey(name:"image_url") String? imageUrl,
    @JsonKey(name: "is_active") @Default(1) int isActive,
    @JsonKey(name: "attributes") @Default([]) List<Attribute>? attributes,
  }) = _Category;

  factory Category.fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);
}