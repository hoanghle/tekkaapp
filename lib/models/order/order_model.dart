import 'package:freezed_annotation/freezed_annotation.dart';
import '../product/product_model.dart';
import 'order_item_model.dart';
import 'order_voucher_model.dart';

part 'order_model.freezed.dart';
part 'order_model.g.dart';

@freezed
class Order with _$Order {
  const factory Order({
    required int id,
    @JsonKey(name: 'order_code') required String orderCode,
    @JsonKey(name: 'user_id') required int userId,
    @JsonKey(name: 'user_name') required String userName,
    @JsonKey(name: 'user_phone') required String userPhone,
    @JsonKey(name: 'user_address') required String userAddress,
    required String payment,
    required String status,
    @JsonKey(name: 'total_price') required num totalPrice,
    @JsonKey(name: 'user_note') String? userNote,
    required int amount,
    @JsonKey(name: 'cancel_reason') String? cancelReason,
    @JsonKey(name: 'confirmed_at') DateTime? confirmedAt,
    @JsonKey(name: 'shipping_at') DateTime? shippingAt,
    @JsonKey(name: 'delivered_at') DateTime? deliveredAt,
    @JsonKey(name: 'completed_at') DateTime? completedAt,
    @JsonKey(name: 'cancelled_at') DateTime? cancelledAt,
    @JsonKey(name: 'createdAt') required DateTime createdAt,
    @JsonKey(name: 'updatedAt') required DateTime updatedAt,
    required List<OrderItem> items,
    @JsonKey(name: 'orderVoucher') OrderVoucher? orderVoucher,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}
