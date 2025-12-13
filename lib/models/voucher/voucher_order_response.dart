import 'package:freezed_annotation/freezed_annotation.dart';

part 'voucher_order_response.freezed.dart';
part 'voucher_order_response.g.dart';

@freezed 
class VoucherOrderResponse with _$VoucherOrderResponse {
  const factory VoucherOrderResponse({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'code') @Default('') String code,
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'value') @Default(0) int value,
    @JsonKey(name: 'description') @Default('') String description,
    @JsonKey(name: 'type') @Default('') String type,
    @JsonKey(name: 'time_start') @Default('') String timeStart,
    @JsonKey(name: 'time_end') @Default('') String timeEnd,
    @JsonKey(name: 'user_limit') @Default(0) int userLimit,
    @JsonKey(name: 'used_count') @Default(0) int usedCount,
    @JsonKey(name: 'max_discount') @Default(0) int maxDiscount,
    @JsonKey(name: 'min_order_value') @Default(0) int minOrderValue,
    @JsonKey(name: 'apply_scope') @Default('all') String applyScope,
    @JsonKey(name: 'voucher_products') @Default([]) List<int> voucherProducts,
    @JsonKey(name: 'is_partially_applicable') @Default(false) bool isPartiallyApplicable,
  }) = _VoucherOrderResponse;

  factory VoucherOrderResponse.fromJson(Map<String, dynamic> json) => _$VoucherOrderResponseFromJson(json);
}