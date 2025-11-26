import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/product_review/product_review_model.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';
import 'package:tekka_flutter_project/widgets/cart/confirm_dialog.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../bloc/review_bloc.dart';

class ReviewItem extends StatelessWidget {
  final ProductReview review;

  const ReviewItem({
    super.key,
    required this.review,
  });

  @override
  Widget build(BuildContext context) {
    final canDelete = SessionData.mine?.role == UserRole.admin ||
        SessionData.mine?.id == review.userId;

    String formatTime(String? createdAt) {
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
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColor.whiteColor,
      ),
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
                          child: Text(
                            review.user?.username ?? 'User',
                            style: AppTextStyle.montStyle.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (canDelete)
                          GestureDetector(
                            onTap: () async {
                              final confirmed = await showConfirmDialog(
                                context: context,
                                title: 'XÓA ĐÁNH GIÁ',
                                message: 'Bạn có chắc chắn muốn xóa đánh giá này?',
                                cancelText: 'Hủy',
                                confirmText: 'Xóa',
                              );
                              if (confirmed && context.mounted) {
                                context.read<ReviewBloc>().add(
                                      ReviewEvent.deleteReview(review.id),
                                    );
                              }
                            },
                            child: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        ...List.generate(5, (index) {
                          return Icon(
                            index < review.rating
                                ? Icons.star
                                : Icons.star_border,
                            size: 16,
                            color: AppColor.starColor,
                          );
                        }),
                        const SizedBox(width: 8),
                        Text(
                          formatTime(review.createdAt),
                          style: AppTextStyle.montStyle.copyWith(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.content,
            style: AppTextStyle.montStyle.copyWith(
              fontSize: 14,
              height: 1.5,
            ),
          ),
          if (review.images.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: review.images.take(4).map((imageUrl) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imageUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[200],
                        child: const Icon(Icons.image_not_supported),
                      );
                    },
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              context.read<ReviewBloc>().add(
                    ReviewEvent.toggleLike(review.id),
                  );
            },
            child: Row(
              children: [
                const Icon(
                  Icons.thumb_up_outlined,
                  size: 16,
                  color: AppColor.primaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  'Hữu ích (${review.likesCount})',
                  style: AppTextStyle.montStyle.copyWith(
                    fontSize: 13,
                    color: AppColor.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            width: double.infinity,
            color: AppColor.greyBorderColor.withOpacity(0.5),
          ),
        ],
      ),
    );
  }
}
