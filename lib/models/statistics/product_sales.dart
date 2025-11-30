import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_sales.freezed.dart';
part 'product_sales.g.dart';

@freezed
class ProductSales with _$ProductSales {
  const factory ProductSales({
    @JsonKey(name: 'total') TotalMonthSale? total,
    @JsonKey(name: 'barChart') List<DaySaleAmount>? daySaleAmount,
    @JsonKey(name: 'pieChart') List<ProductTotalSale>? productTotalSale
  }) = _ProductSales;

  factory ProductSales.fromJson(Map<String, dynamic> json) => _$ProductSalesFromJson(json);
}

@freezed
class TotalMonthSale with _$TotalMonthSale {
  const factory TotalMonthSale({
    @JsonKey(name: 'totalSold') @Default(0) int totalSold,
    @JsonKey(name: 'totalRevenue') @Default(0) double totalRevenue,
  }) = _TotalMonthSale;

  factory TotalMonthSale.fromJson(Map<String, dynamic> json) => _$TotalMonthSaleFromJson(json);
}

@freezed
class DaySaleAmount with _$DaySaleAmount {
  const factory DaySaleAmount({
    @JsonKey(name: 'day') @Default(0) int day,
    @JsonKey(name: 'sold', fromJson: _soldFromJson) @Default(0) int sold,
  }) = _DaySaleAmount;

  factory DaySaleAmount.fromJson(Map<String, dynamic> json) => _$DaySaleAmountFromJson(json);
}

int _soldFromJson(dynamic value) {
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  if (value is int) {
    return value;
  }
  return 0;
}

@freezed
class ProductTotalSale with _$ProductTotalSale {
  const factory ProductTotalSale({
    @JsonKey(name: 'productName') @Default("") String productName,
    @JsonKey(name: 'sold') @Default(0) int sold,
    @JsonKey(name: 'percent') @Default(0) double percent,
  }) = _ProductTotalSale;

  factory ProductTotalSale.fromJson(Map<String, dynamic> json) => _$ProductTotalSaleFromJson(json);
}