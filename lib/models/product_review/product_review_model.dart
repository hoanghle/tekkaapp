import 'package:freezed_annotation/freezed_annotation.dart';
import '../user/user_model.dart';
import 'product_review_like_model.dart';

part 'product_review_model.freezed.dart';
part 'product_review_model.g.dart';

@Freezed(fromJson: true, toJson: true)
class ProductReview with _$ProductReview {
  const factory ProductReview({
    required int id,
    @JsonKey(name: 'product_id', fromJson: _intFromDynamic) required int productId,
    @JsonKey(name: 'user_id', fromJson: _intFromDynamic) required int userId,
    @JsonKey(name: 'order_id', fromJson: _intFromDynamic) required int orderId,
    required String content,
    required int rating,
    @JsonKey(name: 'likes_count', fromJson: _intFromDynamic) @Default(0) int likesCount,
    @JsonKey(name: 'is_deleted', fromJson: _boolFromInt, toJson: _boolToInt) @Default(false) bool isDeleted,
    @Default([]) List<String> images,
    @JsonKey(name: 'created_at', readValue: _readCreatedAt) String? createdAt,
    @JsonKey(name: 'updated_at', readValue: _readUpdatedAt) String? updatedAt,
    User? user,
    @Default([]) List<ProductReviewLike> likes,
  }) = _ProductReview;

  factory ProductReview.fromJson(Map<String, dynamic> json) =>
      _$ProductReviewFromJson(json);
}

int _intFromDynamic(dynamic value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  if (value is double) return value.toInt();
  return 0;
}

bool _boolFromInt(dynamic v) => v == 1 || v == true;
int _boolToInt(bool v) => v ? 1 : 0;

Object? _readCreatedAt(Map json, String key) {
  return json['created_at'] ?? json['createdAt'];
}

Object? _readUpdatedAt(Map json, String key) {
  return json['updated_at'] ?? json['updatedAt'];
}
