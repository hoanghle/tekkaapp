import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/variant_option/variant_option_temp_model.dart';

part 'product_variant_temp_model.freezed.dart';
part 'product_variant_temp_model.g.dart';

@freezed
class ProductVariantTemp with _$ProductVariantTemp {
  const factory ProductVariantTemp({
    @JsonKey(name: "product_id") required int productId,
    @JsonKey(name: "sku") required String sku,
    @JsonKey(name: "price") required int price,
    @JsonKey(name: "amount") required int amount,
    @JsonKey(name: "image_url") String? imageUrl,
    @JsonKey(name: "options") @Default([]) List<VariantOptionTemp> options,
  }) = _ProductVariantTemp;

  factory ProductVariantTemp.fromJson(Map<String, dynamic> json) =>
      _$ProductVariantTempFromJson(json);
}
