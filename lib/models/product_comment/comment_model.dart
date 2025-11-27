import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/user/user_model.dart';

part 'comment_model.freezed.dart';
part 'comment_model.g.dart';

@freezed
class Comment with _$Comment {
  const factory Comment({
    required int id,
    @JsonKey(name: 'user_id') required int userId,
    @JsonKey(name: 'product_id') required int productId,
    @JsonKey(name: 'parent_id') int? parentId,
    @JsonKey(name: 'content') required String content,
    @JsonKey(
      name: 'is_deleted',
      fromJson: _boolFromInt,
      toJson: _boolToInt,
    )
    @Default(false)
    bool isDeleted,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
    User? user,
    @Default([]) List<Comment> replies,
  }) = _Comment;

  factory Comment.fromJson(Map<String, dynamic> json) =>
    _$CommentFromJson(json);
}

bool _boolFromInt(dynamic v) => v == 1 || v == true;
int _boolToInt(bool v) => v ? 1 : 0;
