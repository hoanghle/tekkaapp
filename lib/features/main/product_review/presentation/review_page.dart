import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/product_review/presentation/widget/review_item.dart';
import 'package:tekka_flutter_project/features/main/product_review/presentation/widget/review_stats.dart';
import 'package:tekka_flutter_project/models/product_review/review_stats_model.dart';
import 'package:tekka_flutter_project/usecases/review_usecase.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

import '../bloc/review_bloc.dart';

class ReviewPage extends StatelessWidget {
  final int productId;

  const ReviewPage({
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
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: const MyAppBar(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: AppPadding.pageHorizontalPadding,
              child: Text(
                'đánh giá sản phẩm'.toUpperCase(),
                style: AppTextStyle.headerStyle,
              ),
            ),
            const SizedBox(height: 8),
            
            ValueListenableBuilder<ReviewStats?>(
              valueListenable: statsNotifier,
              builder: (context, stats, _) {
                if (stats == null) return const SizedBox.shrink();
                
                return BlocBuilder<ReviewBloc, ReviewState>(
                  builder: (context, state) {
                    final currentFilter = state is Loaded ? state.currentRatingFilter : null;
                    return Padding(
                      padding: AppPadding.pageHorizontalPadding,
                      child: ReviewStatsWidget(
                        stats: stats,
                        onFilterChanged: (rating) {
                          context.read<ReviewBloc>().add(
                                ReviewEvent.filterByRating(productId, rating),
                              );
                        },
                        currentFilter: currentFilter,
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 8),

            Expanded(
              child: BlocBuilder<ReviewBloc, ReviewState>(
                builder: (context, state) {
                  if (state is Loading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColor.primaryColor,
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
                        child: Text(
                          'Chưa có đánh giá nào',
                          style: AppTextStyle.montStyle.copyWith(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: state.reviews.length + (state.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == state.reviews.length) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: TextButton(
                                onPressed: () {
                                  context.read<ReviewBloc>().add(
                                        ReviewEvent.loadMore(
                                          productId,
                                          rating: state.currentRatingFilter,
                                        ),
                                      );
                                },
                                child: Text(
                                  'Xem thêm đánh giá',
                                  style: AppTextStyle.montStyle.copyWith(
                                    color: AppColor.primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }
                        
                        return ReviewItem(review: state.reviews[index]);
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}