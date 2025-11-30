import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_amount.freezed.dart';
part 'product_amount.g.dart';

@freezed
class ProductAmount with _$ProductAmount {
  const factory ProductAmount({
    @JsonKey(name: 'category') @Default('') String category,
    @JsonKey(name: 'products') @Default([]) List<ProductChart> products,
    @JsonKey(name: 'totalAmount') @Default(0) int totalAmount,
  }) = _ProductAmount;

  factory ProductAmount.fromJson(Map<String, dynamic> json) => _$ProductAmountFromJson(json);
}

@freezed
class ProductChart with _$ProductChart {
  const factory ProductChart({
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'amount', fromJson: _amountFromJson) @Default(0.0) double amount,
  }) = _ProductChart;

  factory ProductChart.fromJson(Map<String, dynamic> json) => _$ProductChartFromJson(json);
}

double _amountFromJson(dynamic value) {
  if (value is int) {
    return value.toDouble();
  }
  if (value is double) {
    return value;
  }
  if (value is String) {
    return double.tryParse(value) ?? 0.0;
  }
  return 0.0;
}