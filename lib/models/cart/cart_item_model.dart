import 'package:freezed_annotation/freezed_annotation.dart';

part 'cart_item_model.freezed.dart';
part 'cart_item_model.g.dart';

@freezed
class CartItem with _$CartItem {
  const factory CartItem({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "cart_id") @Default(0) int cartId,
    @JsonKey(name: "product_id") @Default(0) int productId,
    @JsonKey(name: "variant_id") int? variantId,
    @JsonKey(name: "quantity") @Default(0) int quantity,
    @JsonKey(name: "price") @Default(0.0) double price,
    @JsonKey(name: "note") String? note,
    @JsonKey(name: "product") ProductInCart? product,
    @JsonKey(name: "variant") VariantInCart? variant,
  }) = _CartItem;

  factory CartItem.fromJson(Map<String, dynamic> json) =>
      _$CartItemFromJson(json);
}

@freezed
class ProductInCart with _$ProductInCart {
  const factory ProductInCart({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "name") @Default("") String name,
    @JsonKey(name: "amount") @Default(0) int amount,
    @JsonKey(name: "is_active") @Default(1) int isActive,
    @JsonKey(name: "category_id") @Default(0) int categoryId,
    @JsonKey(name: "image_url") String? imageUrl,
    @JsonKey(name: "price") @Default(0.0) double price,
    @JsonKey(name: "description") String? description,
    @JsonKey(name: "discount") @Default(0) int discount,
    @JsonKey(name: "total_score") @Default(0) int totalScore,
    @JsonKey(name: "total_sold") @Default(0) int totalSold,
  }) = _ProductInCart;

  factory ProductInCart.fromJson(Map<String, dynamic> json) =>
      _$ProductInCartFromJson(json);
}

@freezed
class VariantInCart with _$VariantInCart {
  const factory VariantInCart({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "product_id") @Default(0) int productId,
    @JsonKey(name: "price") @Default(0.0) double price,
    @JsonKey(name: "amount") @Default(0) int amount,
    @JsonKey(name: "sku") @Default("") String sku,
    @JsonKey(name: "image_url") String? imageUrl,
    @JsonKey(name: "total_sold") @Default(0) int totalSold,
    @JsonKey(name: "is_active") @Default(1) int isActive,
    @JsonKey(name: "options") List<VariantOptionInCart>? options,
  }) = _VariantInCart;

  factory VariantInCart.fromJson(Map<String, dynamic> json) =>
      _$VariantInCartFromJson(json);
}
@freezed
class VariantOptionInCart with _$VariantOptionInCart {
  const factory VariantOptionInCart({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "value") @Default("") String value,
  }) = _VariantOptionInCart;

  factory VariantOptionInCart.fromJson(Map<String, dynamic> json) =>
      _$VariantOptionInCartFromJson(json);
}