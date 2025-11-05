import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../models/comment/comment_model.dart';
import '../../../../usecases/comment_usecase.dart';

part 'comment_event.dart';
part 'comment_state.dart';
part 'comment_bloc.freezed.dart';

class CommentBloc extends Bloc<CommentEvent, CommentState> {
  final CommentUseCase _usecase = CommentUseCase();

  CommentBloc() : super(const CommentState.initial()) {
    on<_LoadComments>(_handleLoadComments);
    on<_AddComment>(_handleAddComment);
    on<_DeleteComment>(_handleDeleteComment);
    on<_LoadMoreComments>(_handleLoadMoreComments);
  }

  Future<void> _handleLoadComments(
      _LoadComments event,
      Emitter<CommentState> emit,
      ) async {
    emit(const CommentState.loading());
    final comments = await _usecase.getComments(event.productId);
    emit(CommentState.loaded(
      comments: comments,
      hasMore: comments.length >= event.limit,
      currentPage: event.page,
    ));
  }

  Future<void> _handleAddComment(
      _AddComment event,
      Emitter<CommentState> emit,
      ) async {
    final current = state;
    final success =
    await _usecase.createComment(event.productId, event.content);

    if (success) {
      final comments = await _usecase.getComments(event.productId);
      emit(CommentState.loaded(comments: comments));
    } else if (current is _Loaded) {
      emit(current.copyWith());
    } else {
      emit(const CommentState.error("Thêm bình luận thất bại"));
    }
  }

  Future<void> _handleDeleteComment(
      _DeleteComment event,
      Emitter<CommentState> emit,
      ) async {
    if (state is! _Loaded) return;
    final current = state as _Loaded;

    final success = await _usecase.deleteComment(event.commentId);
    if (success) {
      final updated = current.comments
          .where((element) => element.id != event.commentId)
          .toList();
      emit(current.copyWith(comments: updated));
    } else {
      emit(const CommentState.error("Xóa bình luận thất bại"));
    }
  }

  Future<void> _handleLoadMoreComments(
      _LoadMoreComments event,
      Emitter<CommentState> emit,
      ) async {
    if (state is! _Loaded) return;
    final current = state as _Loaded;

    final newComments = await _usecase.getComments(event.productId);
    final allComments = [...current.comments, ...newComments];

    emit(current.copyWith(
      comments: allComments,
      hasMore: newComments.length >= event.limit,
      currentPage: event.page + 1,
    ));
  }
}
