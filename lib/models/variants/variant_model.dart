import 'package:freezed_annotation/freezed_annotation.dart';
import '../variant_option/variant_option_model.dart';

part 'variant_model.g.dart';
part 'variant_model.freezed.dart';

@freezed
class Variant with _$Variant {
  const factory Variant({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "product_id") int? productId,
    @JsonKey(name: "price") int? price,
    @JsonKey(name: "amount") int? amount,
    @JsonKey(name: "sku") String? sku,
    @JsonKey(name: "image_url") String? imageUrl,
    @JsonKey(name: "total_sold") @Default(0) int totalSold,
    @JsonKey(name: "is_active") @Default(1) int isActive,
    @JsonKey(name: "options") List<VariantOption>? options,
  }) = _Variant;

  factory Variant.fromJson(Map<String, dynamic> json) => _$VariantFromJson(json);
}