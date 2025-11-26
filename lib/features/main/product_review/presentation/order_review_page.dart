import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/product_review/presentation/widget/product_review_card.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import '../bloc/review_bloc.dart';

class OrderReviewPage extends StatefulWidget {
  final int orderId;
  final List<dynamic> orderItems;

  const OrderReviewPage({
    super.key,
    required this.orderId,
    required this.orderItems,
  });

  @override
  State<OrderReviewPage> createState() => _OrderReviewPageState();
}

class _OrderReviewPageState extends State<OrderReviewPage> {
  final ratings = <int, ValueNotifier<int>>{};
  final textControllers = <int, TextEditingController>{};
  final selectedImages = <int, ValueNotifier<List<File>>>{};
  final submittingStatus = <int, ValueNotifier<bool>>{};

  @override
  void initState() {
    super.initState();
    
    for (var item in widget.orderItems) {
      final product = item.product;
      if (product != null) {
        final productId = product.id;
        ratings[productId] = ValueNotifier(5);
        textControllers[productId] = TextEditingController();
        selectedImages[productId] = ValueNotifier([]);
        submittingStatus[productId] = ValueNotifier(false);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productIds = widget.orderItems
          .where((item) => item.product != null)
          .map<int>((item) => item.product.id as int)
          .toList();

      context.read<ReviewBloc>().add(
            ReviewEvent.loadOrderReviews(
              orderId: widget.orderId,
              productIds: productIds,
            ),
          );
    });
  }

  @override
  void dispose() {
    for (var controller in textControllers.values) {
      controller.dispose();
    }
    for (var notifier in ratings.values) {
      notifier.dispose();
    }
    for (var notifier in selectedImages.values) {
      notifier.dispose();
    }
    for (var notifier in submittingStatus.values) {
      notifier.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),
      body: BlocConsumer<ReviewBloc, ReviewState>(
        listener: (context, state) {
          if (state is ReviewCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Đánh giá thành công!'),
                backgroundColor: Colors.green,
              ),
            );
            
            final productId = state.review.productId;
            textControllers[productId]?.clear();
            selectedImages[productId]?.value = [];
            ratings[productId]?.value = 5;
            submittingStatus[productId]?.value = false;
            
            final productIds = widget.orderItems
                .where((item) => item.product != null)
                .map<int>((item) => item.product.id as int)
                .toList();
            context.read<ReviewBloc>().add(
                  ReviewEvent.loadOrderReviews(
                    orderId: widget.orderId,
                    productIds: productIds,
                  ),
                );
          } else if (state is Error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
            
            for (var notifier in submittingStatus.values) {
              notifier.value = false;
            }
          }
        },
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: AppPadding.pageHorizontalPadding,
              child: Text(
                'đánh giá đơn hàng'.toUpperCase(),
                style: AppTextStyle.headerStyle,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Builder(
                builder: (context) {
                  final isLoading = state is Loading;
                  final reviewedStatus = state is OrderReviewsLoaded 
                      ? state.reviewedStatus 
                      : <int, bool>{};

                  return ListView.builder(
                    padding: AppPadding.pageHorizontalPadding,
                    itemCount: widget.orderItems.length,
                    itemBuilder: (context, index) {
                      final item = widget.orderItems[index];
                      final product = item.product;

                      if (product == null) return const SizedBox.shrink();

                      final productId = product.id;

                      return ValueListenableBuilder<int>(
                        valueListenable: ratings[productId]!,
                        builder: (context, rating, _) {
                          return ValueListenableBuilder<List<File>>(
                            valueListenable: selectedImages[productId]!,
                            builder: (context, images, _) {
                              return ValueListenableBuilder<bool>(
                                valueListenable: submittingStatus[productId]!,
                                builder: (context, isSubmitting, _) {
                                  return ProductReviewCard(
                                    product: product,
                                    orderItem: item,
                                    rating: rating,
                                    controller: textControllers[productId]!,
                                    isReviewed: reviewedStatus[productId] ?? false,
                                    isLoading: isLoading && !reviewedStatus.containsKey(productId),
                                    isSubmitting: isSubmitting,
                                    images: images,
                                onRatingChanged: (newRating) {
                                  ratings[productId]!.value = newRating;
                                },
                                onImagesChanged: (newImages) {
                                  selectedImages[productId]!.value = newImages;
                                },
                                    onSubmit: () async {
                                      submittingStatus[productId]!.value = true;
                                      
                                      final bloc = context.read<ReviewBloc>();
                                      List<String> imageUrls = [];
                                      
                                      if (images.isNotEmpty) {
                                        for (final file in images) {
                                          bloc.add(ReviewEvent.uploadImages(imageFiles: [file]));
                                        }
                                        
                                        await for (final state in bloc.stream) {
                                          if (state is ImagesUploaded) {
                                            imageUrls.addAll(state.imageUrls);
                                            if (imageUrls.length >= images.length) break;
                                          } else if (state is Error) {
                                            submittingStatus[productId]!.value = false;
                                            break;
                                          }
                                        }
                                      }
                                      bloc.add(
                                        ReviewEvent.createReview(
                                          productId: productId,
                                          orderId: widget.orderId,
                                          rating: rating,
                                          content: textControllers[productId]!.text.trim(),
                                          images: imageUrls,
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
