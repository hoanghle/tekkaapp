import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/product_comment/comment_model.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';
import 'package:tekka_flutter_project/widgets/cart/confirm_dialog.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../bloc/comment_item_bloc.dart';
import 'comment_input_box.dart';
import '../../../bloc/comment_bloc.dart';

class CommentItem extends StatefulWidget {
  final Comment comment;
  final int productId;
  final int? parentCommentId;

  const CommentItem({
    super.key,
    required this.comment,
    required this.productId,
    this.parentCommentId,
  });

  @override
  State<CommentItem> createState() => _CommentItemState();
}

class _CommentItemState extends State<CommentItem> {
  final TextEditingController _replyController = TextEditingController();
  static const int _replyPreviewCount = 3;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  String _formatTime(String? createdAt) {
    if (createdAt == null || createdAt.isEmpty || createdAt == 'null') {
      return 'Vừa xong';
    }
    try {
      final dateTime = DateTime.parse(createdAt);
      timeago.setLocaleMessages('vi', timeago.ViShortMessages());
      return timeago.format(dateTime, locale: 'vi');
    } catch (e) {
      return 'Vừa xong';
    }
  }

  Future<void> _showDeleteDialog(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'XÓA BÌNH LUẬN',
      message: 'Bạn có chắc chắn muốn xóa bình luận này?',
      cancelText: 'Hủy',
      confirmText: 'Xóa',
    );

    if (confirmed && context.mounted) {
      context.read<CommentBloc>().add(
        CommentEvent.deleteComment(widget.comment.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CommentItemBloc(),
      child: BlocBuilder<CommentBloc, CommentState>(
        builder: (context, commentState) {
          final isReplyInputOpen = commentState is Loaded &&
              commentState.openReplyInputId == widget.comment.id;

          return BlocBuilder<CommentItemBloc, CommentItemState>(
            builder: (context, itemState) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundImage: AssetImage(AppString.userDefaultAvatar),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        widget.comment.user?.username ?? 'User',
                                        style: AppTextStyle.montStyle.copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        softWrap: false,
                                      ),
                                    ),
                                    if (widget.comment.user?.role == UserRole.admin) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColor.primaryColor.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'QTV',
                                          style: AppTextStyle.montStyle.copyWith(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColor.primaryColor,
                                          ),
                                        ),
                                      ),
                                    ],

                                    const SizedBox(width: 8),

                                    const Icon(Icons.access_time, size: 12, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatTime(widget.comment.createdAt),
                                      style: AppTextStyle.montStyle.copyWith(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                )

                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  widget.comment.content,
                                  style: AppTextStyle.montStyle.copyWith(
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ),

                              if (SessionData.mine?.role == UserRole.admin ||
                                  SessionData.mine?.id == widget.comment.user?.id)                                GestureDetector(
                                  onTap: () => _showDeleteDialog(context),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                              onTap: () {
                                context.read<CommentBloc>().add(
                                      CommentEvent.toggleReplyInput(widget.comment.id),
                                    );
                                final username =
                                    widget.comment.user?.username ?? '';
                                _replyController.text = '@$username ';
                              },
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    AppString.commentIcon,
                                    width: 14,
                                    height: 14,
                                    color: AppColor.primaryColor,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Phản hồi',
                                    style: AppTextStyle.montStyle.copyWith(
                                      fontSize: 13,
                                      color: AppColor.primaryColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isReplyInputOpen) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(left: 52),
                    child: CommentInputBox(
                      controller: _replyController,
                      hint: 'Viết phản hồi...',
                      onSend: () {
                        final content = _replyController.text.trim();
                        if (content.isNotEmpty) {
                          final targetParentId =
                              widget.parentCommentId ?? widget.comment.id;

                          context.read<CommentBloc>().add(
                                CommentEvent.createReply(
                                  widget.productId,
                                  targetParentId,
                                  content,
                                ),
                              );
                          _replyController.clear();
                        }
                      },
                    ),
                  ),
                ],
                if (widget.comment.replies.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(left: 52),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...(itemState.showAllReplies
                                ? widget.comment.replies
                                : widget.comment.replies
                                    .take(_replyPreviewCount))
                            .map(
                          (reply) => CommentItem(
                            comment: reply,
                            productId: widget.productId,
                            parentCommentId: widget.comment.id,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (widget.comment.replies.length > _replyPreviewCount)
                          GestureDetector(
                            onTap: () {
                              context.read<CommentItemBloc>().add(
                                    const CommentItemEvent
                                        .toggleShowAllReplies(),
                                  );
                            },
                            child: Text(
                              itemState.showAllReplies
                                  ? "Ẩn bớt phản hồi"
                                  : "Xem thêm ${widget.comment.replies.length - _replyPreviewCount} phản hồi",
                              style: AppTextStyle.montStyle.copyWith(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
