import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_stats_model.freezed.dart';
part 'review_stats_model.g.dart';

@freezed
class ReviewStats with _$ReviewStats {
  const factory ReviewStats({
    @JsonKey(name: 'ratingAvg') @Default(0.0) double ratingAvg,
    @JsonKey(name: 'ratingCounts') required Map<String, int> ratingCounts,
  }) = _ReviewStats;

  factory ReviewStats.fromJson(Map<String, dynamic> json) =>
      _$ReviewStatsFromJson(json);
}
