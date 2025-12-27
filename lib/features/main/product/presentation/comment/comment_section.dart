import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/features/main/product/presentation/comment/widgets/comment_input_box.dart';
import 'package:tekka_flutter_project/features/main/product/presentation/comment/widgets/comment_item.dart';

import '../../../../../core/constants/ui_values.dart';
import '../../bloc/comment_bloc.dart';

class CommentSection extends StatefulWidget {
  final int productId;
  
  const CommentSection({
    super.key,
    required this.productId,
  });

  @override
  State<CommentSection> createState() => _CommentSectionState();
}

class _CommentSectionState extends State<CommentSection> {
  final TextEditingController _controller = TextEditingController();
  late CommentBloc _commentBloc;

  @override
  void initState() {
    super.initState();
    _commentBloc = CommentBloc();
    _commentBloc.add(CommentEvent.getComments(widget.productId));
  }

  @override
  void dispose() {
    _controller.dispose();
    _commentBloc.close();
    super.dispose();
  }

  void _handleSendComment() {
    final content = _controller.text.trim();
    if (content.isEmpty) return;

    _commentBloc.add(CommentEvent.createComment(widget.productId, content));
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _commentBloc,
      child: Container(
        width: double.infinity,
        color: AppColor.whiteColor,
        child: Padding(
          padding: AppPadding.pageHorizontalPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Bình luận",
                style: AppTextStyle.lableStyle.copyWith(
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 8),
              CommentInputBox(
                controller: _controller,
                onSend: _handleSendComment,
              ),
              const SizedBox(height: 16),
              BlocBuilder<CommentBloc, CommentState>(
                builder: (context, state) {
                  if (state is Initial)
                    return const SizedBox.shrink();
                  if (state is Loading){
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(
                          color: AppColor.primaryColor,
                        ),
                      ),
                    );
                  }
                  if (state is Error){
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          state.message,
                          style: AppTextStyle.montStyle.copyWith(
                            color: Colors.red,
                          ),
                        ),
                      ),
                    );
                  }
                  if (state is Loaded) {
                    final comments = state.comments;
                    final hasMore = state.hasMore;
                    final page = state.page;
                    final limit = state.limit;
                    final totalPages = state.totalPages;
                    if (comments.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            'Chưa có bình luận nào',
                            style: AppTextStyle.montStyle.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        ...comments.map((comment) => CommentItem(
                          comment: comment,
                          productId: widget.productId,
                        )),
                        if (hasMore) ...[
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              _commentBloc.add(
                                CommentEvent.loadMore(widget.productId),
                              );
                            },
                            child: Text(
                              'Xem thêm bình luận',
                              style: AppTextStyle.montStyle.copyWith(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
