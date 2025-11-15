import 'package:freezed_annotation/freezed_annotation.dart';

part 'voucher_product.freezed.dart';
part 'voucher_product.g.dart';

@freezed
class VoucherProduct with _$VoucherProduct {
  const factory VoucherProduct({
    @JsonKey(name: 'id') required int id,
    @JsonKey(name: 'product_id') required int productId,
    @JsonKey(name: 'voucher_id') required int voucherId,
  }) = _VoucherProduct;

  factory VoucherProduct.fromJson(Map<String, dynamic> json) => _$VoucherProductFromJson(json);
}