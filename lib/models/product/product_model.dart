import 'package:freezed_annotation/freezed_annotation.dart';
import '../category/category_model.dart';
import '../product_attribute/product_attribute_model.dart';
import '../variants/variant_model.dart';

part 'product_model.g.dart';
part 'product_model.freezed.dart';

@freezed
class Product with _$Product {
  const Product._();

  const factory Product({
    @JsonKey(name: "id") @Default(0) int id,
    @JsonKey(name: "name") @Default("") String name,
    @JsonKey(name: "amount") @Default(0) int amount,
    @JsonKey(name: "is_active") @Default(1) int isActive,
    @JsonKey(name: "category_id") int? categoryId,
    @JsonKey(name: "image_url") String? imageUrl,
    @JsonKey(name: "price") @Default(0) int price,
    @JsonKey(name: "description") String? description,
    @JsonKey(name: "discount") @Default(0) int discount,
    @JsonKey(name: "total_score") @Default(0) double totalScore,
    @JsonKey(name: "total_sold") @Default(0) int totalSold,
    @JsonKey(name: "category") Category? category,
    @JsonKey(name: "attributes") List<ProductAttribute>? attributes,
    @JsonKey(name: "variants") List<Variant>? variants,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);

  int get minVariantPrice {
    if (variants == null || variants!.isEmpty) {
      return price;
    }
    
    int? minPrice;
    for (var variant in variants!) {
      if (variant.price != null) {
        if (minPrice == null || variant.price! < minPrice) {
          minPrice = variant.price!;
        }
      }
    }
    return minPrice ?? price;
  }

  int get maxVariantPrice {
    if (variants == null || variants!.isEmpty) {
      return price;
    }
    
    int? maxPrice;
    for (var variant in variants!) {
      if (variant.price != null) {
        if (maxPrice == null || variant.price! > maxPrice) {
          maxPrice = variant.price!;
        }
      }
    }
    return maxPrice ?? price;
  }
}
