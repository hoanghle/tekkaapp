import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'comment_item_event.dart';
part 'comment_item_state.dart';
part 'comment_item_bloc.freezed.dart';

class CommentItemBloc extends Bloc<CommentItemEvent, CommentItemState> {
  CommentItemBloc() : super(const CommentItemState()) {
    on<_ToggleShowAllReplies>(_handleToggleShowAllReplies);
  }

  Future<void> _handleToggleShowAllReplies(
      _ToggleShowAllReplies event,
      Emitter<CommentItemState> emit,
      ) async {
    emit(state.copyWith(showAllReplies: !state.showAllReplies));
  }
}
