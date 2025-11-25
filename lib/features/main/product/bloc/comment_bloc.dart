import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../models/product_comment/comment_model.dart';
import '../../../../usecases/comment_usecase.dart';

part 'comment_event.dart';
part 'comment_state.dart';
part 'comment_bloc.freezed.dart';

class CommentBloc extends Bloc<CommentEvent, CommentState> {
  final CommentUseCase _useCase = CommentUseCase();
  CommentBloc() : super(const CommentState.initial()) {
    on<_GetComments>(_handleGetComments);
    on<_LoadMore>(_handleLoadMore);
    on<_CreateComment>(_handleCreateComment);
    on<_CreateReply>(_handleCreateReply);
    on<_DeleteComment>(_handleDeleteComment);
  }
  Future<void> _handleGetComments(
      _GetComments event,
      Emitter<CommentState> emit,
      ) async {
    emit(const CommentState.loading());

    try {
      final res = await _useCase.getComments(event.productId, page: 1, limit: 3);

      emit(
        CommentState.loaded(
          comments: res['comments'],
          page: 1,
          limit: 3,
          totalPages: res['pagination']['totalPages'],
          hasMore: res['pagination']['hasMore'],
        ),
      );
    } catch (e) {
      emit(CommentState.error('Lỗi khi tải bình luận: $e'));
    }
  }


  Future<void> _handleLoadMore(
      _LoadMore event,
      Emitter<CommentState> emit,
      ) async {
    final current = state;
    if (current is! Loaded) return;
    if (!current.hasMore) return;

    final nextPage = current.page + 1;

    try {
      final res = await _useCase.getComments(event.productId, page: nextPage, limit: 3);

      emit(
        current.copyWith(
          comments: [...current.comments, ...res['comments']],
          page: nextPage,
          hasMore: res['pagination']['hasMore'],
        ),
      );
    } catch (e) {
      print('Error loading more comments: $e');
    }
  }

  Future<void> _handleCreateComment(
      _CreateComment event,
      Emitter<CommentState> emit,
      ) async {
    try {
      final newComment = await _useCase.createComment(event.productId, event.content);
      
      if (newComment == null) {
        emit(const CommentState.error('Không thể đăng bình luận'));
        return;
      }

      if (state is! Loaded) return;
      final current = state as Loaded;

      // Thêm comment mới vào đầu danh sách
      emit(
        current.copyWith(
          comments: [newComment, ...current.comments],
        ),
      );
    } catch (e) {
      emit(CommentState.error('Lỗi khi đăng bình luận: $e'));
    }
  }

  Future<void> _handleCreateReply(
      _CreateReply event,
      Emitter<CommentState> emit,
      ) async {
    try {
      final newReply = await _useCase.createComment(
        event.productId,
        event.content,
        parentId: event.parentId,
      );
      if (newReply == null) {
        emit(const CommentState.error('Không thể đăng phản hồi'));
        return;
      }

      if (state is! Loaded) return;
      final current = state as Loaded;

      // Thêm reply vào parent comment
      final updatedComments = _addReplyToComment(
        current.comments,
        event.parentId,
        newReply,
      );

      emit(
        current.copyWith(
          comments: updatedComments,
        ),
      );
    } catch (e) {
      emit(CommentState.error('Lỗi khi đăng phản hồi: $e'));
    }
  }

  Future<void> _handleDeleteComment(
      _DeleteComment event,
      Emitter<CommentState> emit,
      ) async {
    try {
      final ok = await _useCase.deleteComment(event.commentId);
      if (!ok) {
        emit(const CommentState.error('Không thể xóa bình luận'));
        return;
      }

      if (state is! Loaded) return;
      final current = state as Loaded;

      final updatedComments = _removeCommentRecursive(
        current.comments,
        event.commentId,
      );

      emit(
        current.copyWith(
          comments: updatedComments,
        ),
      );
    } catch (e) {
      emit(CommentState.error('Lỗi khi xóa bình luận: $e'));
    }
  }

  List<Comment> _addReplyToComment(
    List<Comment> comments,
    int parentId,
    Comment newReply,
  ) {
    return comments.map((comment) {
      if (comment.id == parentId) {
        // Tìm thấy parent, thêm reply vào ĐẦU danh sách replies (mới nhất lên trước)
        return comment.copyWith(
          replies: [newReply, ...comment.replies],
        );
      }
      // Không tìm trong nested replies vì chỉ có 2 bậc
      // Reply của reply sẽ được backend flatten về cùng parent
      return comment;
    }).toList();
  }

  List<Comment> _removeCommentRecursive(List<Comment> comments, int commentId) {
    return comments
        .where((c) => c.id != commentId)
        .map((c) {
          if (c.replies.isNotEmpty) {
            return c.copyWith(
              replies: _removeCommentRecursive(c.replies, commentId),
            );
          }
          return c;
        })
        .toList();
  }
}
