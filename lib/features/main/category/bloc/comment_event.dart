part of 'comment_bloc.dart';

@freezed
class CommentEvent with _$CommentEvent {
  const factory CommentEvent.loadComments({
    required int productId,
    @Default(1) int page,
    @Default(10) int limit,
  }) = _LoadComments;
  const factory CommentEvent.addComment({
    required int productId,
    required String content,
  }) = _AddComment;
  const factory CommentEvent.deleteComment({
    required int commentId,
  }) = _DeleteComment;
  const factory CommentEvent.loadMoreComments({
    required int productId,
    required int page,
    required int limit,
  }) = _LoadMoreComments;
}
