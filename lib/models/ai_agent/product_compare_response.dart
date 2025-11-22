import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_compare_response.freezed.dart';
part 'product_compare_response.g.dart';

@freezed 
class ProductCompareResponse with _$ProductCompareResponse {
  const factory ProductCompareResponse({
    @JsonKey(name: 'product_id') @Default(0) int productId,
    @JsonKey(name: 'product_name') @Default('') String productName,
    @JsonKey(name: 'attributes') @Default([]) List<ProductAttributeCompare> attributes,
  }) = _ProductCompareResponse;

  factory ProductCompareResponse.fromJson(Map<String, dynamic> json) => _$ProductCompareResponseFromJson(json);
}

@freezed
class ProductAttributeCompare with _$ProductAttributeCompare {
  const factory ProductAttributeCompare({
    @JsonKey(name: 'attribute_id') @Default(0) int attributeId,
    @JsonKey(name: 'attribute_name') @Default('') String attributeName,
    @JsonKey(name: 'value') @Default('') String attributeValue,
  }) = _ProductAttributeCompare;

  factory ProductAttributeCompare.fromJson(Map<String, dynamic> json) => _$ProductAttributeCompareFromJson(json);
}