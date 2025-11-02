import 'package:freezed_annotation/freezed_annotation.dart';

part 'category_attribute_model.g.dart';
part 'category_attribute_model.freezed.dart';

@freezed
class CategoryAttribute with _$CategoryAttribute {
  const factory CategoryAttribute({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "category_id") required int categoryId,
    @JsonKey(name: "attribute_id") required int attributeId,
  }) = _CategoryAttribute;

  factory CategoryAttribute.fromJson(Map<String, dynamic> json) => _$CategoryAttributeFromJson(json);
}