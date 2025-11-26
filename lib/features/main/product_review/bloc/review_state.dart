part of 'review_bloc.dart';

@freezed
class ReviewState with _$ReviewState {
  const factory ReviewState.initial() = Initial;
  const factory ReviewState.loading() = Loading;
  const factory ReviewState.loaded({
    required List<ProductReview> reviews,
    required int page,
    required int limit,
    required int totalPages,
    required bool hasMore,
    int? currentRatingFilter,
  }) = Loaded;
  const factory ReviewState.error(String message) = Error;
  const factory ReviewState.reviewCreated(ProductReview review) = ReviewCreated;
  const factory ReviewState.reviewChecked({
    required int productId,
    required bool isReviewed,
  }) = ReviewChecked;
  const factory ReviewState.orderReviewsLoaded({
    required Map<int, bool> reviewedStatus,
  }) = OrderReviewsLoaded;
  const factory ReviewState.imagesUploaded({
    required List<String> imageUrls,
  }) = ImagesUploaded;
}
