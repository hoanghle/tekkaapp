part of 'comment_bloc.dart';

@freezed
class CommentEvent with _$CommentEvent {
  const factory CommentEvent.getComments(int productId) = _GetComments;
  const factory CommentEvent.loadMore(int productId) = _LoadMore;
  const factory CommentEvent.createComment(int productId, String content) = _CreateComment;
  const factory CommentEvent.createReply(int productId, int parentId, String content) = _CreateReply;
  const factory CommentEvent.deleteComment(int commentId) = _DeleteComment;
  const factory CommentEvent.toggleReplyInput(int commentId) = _ToggleReplyInput;
}
