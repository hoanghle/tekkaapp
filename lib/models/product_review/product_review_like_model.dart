import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_review_like_model.freezed.dart';
part 'product_review_like_model.g.dart';

@freezed
class ProductReviewLike with _$ProductReviewLike {
  const factory ProductReviewLike({
    int? id,
    @JsonKey(name: 'review_id') int? reviewId,
    @JsonKey(name: 'user_id') required int userId,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
  }) = _ProductReviewLike;

  factory ProductReviewLike.fromJson(Map<String, dynamic> json) =>
      _$ProductReviewLikeFromJson(json);
}
