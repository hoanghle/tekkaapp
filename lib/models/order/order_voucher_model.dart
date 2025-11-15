import 'package:freezed_annotation/freezed_annotation.dart';

import '../voucher/voucher.dart';

part 'order_voucher_model.freezed.dart';
part 'order_voucher_model.g.dart';

@freezed
class OrderVoucher with _$OrderVoucher {
  const factory OrderVoucher({
    required int id,
    @JsonKey(name: 'order_id') required int orderId,
    @JsonKey(name: 'voucher_id') required int voucherId,
    @JsonKey(name: 'discount_amount') required num discountAmount,
    @JsonKey(name: 'applied_at') required DateTime appliedAt,
    Voucher? voucher,
  }) = _OrderVoucher;

  factory OrderVoucher.fromJson(Map<String, dynamic> json) =>
      _$OrderVoucherFromJson(json);
}
