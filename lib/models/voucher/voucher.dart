import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/voucher/voucher_product.dart';
import 'package:tekka_flutter_project/models/voucher/voucher_status.dart';

part 'voucher.freezed.dart';
part 'voucher.g.dart';

@freezed
class Voucher with _$Voucher {
  const factory Voucher({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'code') @Default('') String code,
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'description') @Default('') String description,
    @JsonKey(name: 'value') @Default(0.0) double value,
    @JsonKey(name: 'time_start') required DateTime timeStart,
    @JsonKey(name: 'time_end') required DateTime timeEnd,
    @JsonKey(name: 'types') @Default('') String type,
    @JsonKey(name: 'min_order_value') @Default(0) int minOrderValue,
    @JsonKey(name: 'max_discount') @Default(0) int maxDiscount,
    @JsonKey(name: 'usage_limit') @Default(0) int usageLimit,
    @JsonKey(name: 'used_count') @Default(0) int usedCount,
    @JsonKey(name: 'apply_scope') @Default('') String applyScope,
    @JsonKey(name: 'user_limit') @Default(0) int userLimit,
    @JsonKey(
      name: 'status',
      fromJson: voucherStatusFromJson,
      toJson: voucherStatusToJson,
    )
    @Default(VoucherStatus.active)
    VoucherStatus voucherStatus,
    @JsonKey(name: 'is_required_code') @Default(0) int isRequired,
    @JsonKey(name: 'voucher_products')
    @Default([])
    List<VoucherProduct> appliedProducts,
    @JsonKey(name: 'is_partially_applicable') @Default(false) bool isPartiallyApplicable,
  }) = _Voucher;

  factory Voucher.fromJson(Map<String, dynamic> json) =>
      _$VoucherFromJson(json);
}

VoucherStatus voucherStatusFromJson(String value) =>
    VoucherStatusX.fromString(value);
String voucherStatusToJson(VoucherStatus status) => status.label;
