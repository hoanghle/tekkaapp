import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_status_stats.freezed.dart';
part 'order_status_stats.g.dart';

@freezed
class OrderStatusStats with _$OrderStatusStats {
  const factory OrderStatusStats({
    @JsonKey(name: 'pending') @Default(0) int pending,
    @JsonKey(name: 'confirmed') @Default(0) int confirmed,
    @JsonKey(name: 'shipping') @Default(0) int shipping,
    @JsonKey(name: 'delivered') @Default(0) int delivered,
    @JsonKey(name: 'completed') @Default(0) int completed,
    @JsonKey(name: 'cancelled') @Default(0) int cancelled,
  }) = _OrderStatusStats;

  factory OrderStatusStats.fromJson(Map<String, dynamic> json) =>
      _$OrderStatusStatsFromJson(json);
}
