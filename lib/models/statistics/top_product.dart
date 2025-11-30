import 'package:freezed_annotation/freezed_annotation.dart';

part 'top_product.freezed.dart';
part 'top_product.g.dart';

@freezed
class TopProduct with _$TopProduct {
  const factory TopProduct({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'sold') @Default(0) int sold,
    @JsonKey(name: 'revenue') @Default(0) double revenue,
  }) = _TopProduct;

  factory TopProduct.fromJson(Map<String, dynamic> json) =>
      _$TopProductFromJson(json);
}
