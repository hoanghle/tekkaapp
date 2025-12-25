import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/product_review/presentation/review_page.dart';
import 'package:tekka_flutter_project/features/main/product_review/presentation/widget/review_item.dart';
import 'package:tekka_flutter_project/features/main/product_review/presentation/widget/review_stats.dart';
import 'package:tekka_flutter_project/models/product_review/review_stats_model.dart';
import 'package:tekka_flutter_project/usecases/review_usecase.dart';

import '../bloc/review_bloc.dart';

class ReviewSection extends StatelessWidget {
  final int productId;

  const ReviewSection({
    super.key,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    final statsNotifier = ValueNotifier<ReviewStats?>(null);
    
    ReviewUseCase().getReviewStars(productId).then((stats) {
      statsNotifier.value = stats;
    });

    return BlocProvider(
      create: (_) => ReviewBloc()..add(ReviewEvent.getReviews(productId)),
      child: Container(
        width: double.infinity,
        color: AppColor.whiteColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8,),
            ValueListenableBuilder<ReviewStats?>(
              valueListenable: statsNotifier,
              builder: (context, stats, _) {
                if (stats == null) return const SizedBox.shrink();
                
                return ReviewStatsWidget(
                  stats: stats,
                  padding: AppPadding.pageHorizontalPadding,

                );
              },
            ),

            const SizedBox(height: 8),

            BlocBuilder<ReviewBloc, ReviewState>(
              builder: (context, state) {
                if (state is Loading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(
                        color: AppColor.primaryColor,
                      ),
                    ),
                  );
                }
                if (state is Error) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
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
                  if (state.reviews.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(
                          'Chưa có đánh giá nào',
                          style: AppTextStyle.montStyle.copyWith(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }

                  final displayReviews = state.reviews.take(3).toList();
                  final hasMore = state.reviews.length > 3 || state.hasMore;
                  
                  return Column(
                    children: [
                      Container(
                        color: AppColor.whiteColor,
                        child: Column(
                          children: displayReviews
                              .map((review) => ReviewItem(review: review))
                              .toList(),
                        ),
                      ),
                      
                      if (hasMore)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ReviewPage(productId: productId),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColor.primaryColor,
                              side: const BorderSide(color: AppColor.primaryColor),
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                            ),
                            child: Text(
                              'Xem tất cả đánh giá',
                              style: AppTextStyle.montStyle.copyWith(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}
