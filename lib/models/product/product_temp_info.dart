import 'package:freezed_annotation/freezed_annotation.dart';
import '../variants/variant_model.dart';

part 'product_temp_info.freezed.dart';
part 'product_temp_info.g.dart';

@freezed
class ProductTempInfo with _$ProductTempInfo {
  const factory ProductTempInfo({
    @JsonKey(name: "product_id") int? productId, // ID sau khi tạo product
    @JsonKey(name: "name") @Default("") String name,
    @JsonKey(name: "price") @Default(0) int price,
    @JsonKey(name: "amount") @Default(0) int amount,
    @JsonKey(name: "discount") @Default(0) int discount,
    @JsonKey(name: "description") @Default("") String description,
    @JsonKey(name: "category_id") @Default(0) int categoryId,
    @JsonKey(name: "image_url") @Default("") String imageUrl,
    @JsonKey(name: "temp_attributes")
    @Default([])
    List<Map<String, dynamic>> tempAttributes,
    @JsonKey(name: "temp_variants")
    @Default([])
    List<Variant> tempVariants, // Lưu variants tạm
  }) = _ProductTempInfo;

  factory ProductTempInfo.fromJson(Map<String, dynamic> json) =>
      _$ProductTempInfoFromJson(json);
}
