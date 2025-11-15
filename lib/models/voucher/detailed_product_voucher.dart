import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/category/category_model.dart';

part 'detailed_product_voucher.g.dart';
part 'detailed_product_voucher.freezed.dart';

@freezed
class DetailedProductVoucher with _$DetailedProductVoucher {
  const factory DetailedProductVoucher({
    @JsonKey(name: "id") @Default(0) int productId,
    @JsonKey(name: "name") @Default("") String productName,
    @JsonKey(name: "category") required Category category, 
  }) = _DetailedProductVoucher;

  factory DetailedProductVoucher.fromJson(Map<String, dynamic> json) =>
      _$DetailedProductVoucherFromJson(json);
}
