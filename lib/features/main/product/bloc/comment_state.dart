part of 'comment_bloc.dart';

@freezed
class CommentState with _$CommentState {
  const factory CommentState.initial() = Initial;
  const factory CommentState.loading() = Loading;
  const factory CommentState.loaded({
    required List<Comment> comments,
    required int page,
    required int limit,
    required int totalPages,
    required bool hasMore,
    int? openReplyInputId, // ID của comment đang mở reply input (null = tất cả đóng)
  }) = Loaded;
  const factory CommentState.error(String message) = Error;
}
