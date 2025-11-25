part of 'comment_item_bloc.dart';

@freezed
class CommentItemEvent with _$CommentItemEvent {
  const factory CommentItemEvent.toggleShowAllReplies() = _ToggleShowAllReplies;
}
