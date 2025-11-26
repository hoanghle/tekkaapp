import 'package:freezed_annotation/freezed_annotation.dart';
import '../user/user_model.dart';
import 'product_review_like_model.dart';

part 'product_review_model.freezed.dart';
part 'product_review_model.g.dart';

@freezed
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
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
    User? user,
    @Default([]) List<ProductReviewLike> likes,
  }) = _ProductReview;

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    final normalizedJson = {
      ...json,
      if (json.containsKey('createdAt') && !json.containsKey('created_at'))
        'created_at': json['createdAt'],
      if (json.containsKey('updatedAt') && !json.containsKey('updated_at'))
        'updated_at': json['updatedAt'],
    };
    return _$ProductReviewFromJson(normalizedJson);
  }
}

int _intFromDynamic(dynamic value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  if (value is double) return value.toInt();
  return 0;
}

bool _boolFromInt(dynamic v) => v == 1 || v == true;
int _boolToInt(bool v) => v ? 1 : 0;
