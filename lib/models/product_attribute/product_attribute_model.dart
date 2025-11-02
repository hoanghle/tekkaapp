import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/attribute/attribute_model.dart';

part 'product_attribute_model.g.dart';
part 'product_attribute_model.freezed.dart';

@freezed
class ProductAttribute with _$ProductAttribute {
  const factory ProductAttribute({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "product_id") int? productId, // 🔹 cho phép null, backend có thể omit
    @JsonKey(name: "attribute_id") int? attributeId,
    @JsonKey(name: "value") String? value,
    @JsonKey(name: "attribute") Attribute? attribute,
  }) = _ProductAttribute;

  factory ProductAttribute.fromJson(Map<String, dynamic> json) =>
      _$ProductAttributeFromJson(json);
}
