import 'package:freezed_annotation/freezed_annotation.dart';
import '../attribute/attribute_model.dart';

part 'variant_option_model.g.dart';
part 'variant_option_model.freezed.dart';

@freezed
class VariantOption with _$VariantOption {
  const factory VariantOption({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "variant_id") int? variantId,
    @JsonKey(name: "attribute_id") int? attributeId,
    @JsonKey(name: "value") String? value,
    @JsonKey(name: "attribute") Attribute? attribute,
  }) = _VariantOption;

  factory VariantOption.fromJson(Map<String, dynamic> json) => _$VariantOptionFromJson(json);
}