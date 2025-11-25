part of 'comment_item_bloc.dart';

@freezed
class CommentItemState with _$CommentItemState {
  const factory CommentItemState({
    @Default(false) bool showReplyInput,
    @Default(false) bool showAllReplies,
  }) = _CommentItemState;}
