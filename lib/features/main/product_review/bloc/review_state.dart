part of 'review_bloc.dart';

class ReviewFormData {
  final int rating;
  final List<File> images;
  final bool isSubmitting;

  ReviewFormData({
    this.rating = 5,
    this.images = const [],
    this.isSubmitting = false,
  });

  ReviewFormData copyWith({
    int? rating,
    List<File>? images,
    bool? isSubmitting,
  }) {
    return ReviewFormData(
      rating: rating ?? this.rating,
      images: images ?? this.images,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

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
  const factory ReviewState.formUpdated({
    required Map<int, ReviewFormData> formData,
  }) = FormUpdated;
  const factory ReviewState.imagePickError(String message) = ImagePickError;
}
