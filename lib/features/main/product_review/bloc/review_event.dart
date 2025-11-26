part of 'review_bloc.dart';

@freezed
class ReviewEvent with _$ReviewEvent {
  const factory ReviewEvent.getReviews(int productId, {int? rating}) = _GetReviews;
  const factory ReviewEvent.loadMore(int productId, {int? rating}) = _LoadMore;
  const factory ReviewEvent.createReview({
    required int productId,
    required int orderId,
    required int rating,
    required String content,
    List<String>? images,
  }) = _CreateReview;
  const factory ReviewEvent.toggleLike(int reviewId) = _ToggleLike;
  const factory ReviewEvent.deleteReview(int reviewId) = _DeleteReview;
  const factory ReviewEvent.filterByRating(int productId, int? rating) = _FilterByRating;
  const factory ReviewEvent.checkReviewed({
    required int orderId,
    required int productId,
  }) = _CheckReviewed;
  const factory ReviewEvent.loadOrderReviews({
    required int orderId,
    required List<int> productIds,
  }) = _LoadOrderReviews;
  const factory ReviewEvent.uploadImages({
    required List<dynamic> imageFiles,
  }) = _UploadImages;
}
