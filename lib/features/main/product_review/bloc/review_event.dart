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
  const factory ReviewEvent.updateRating({
    required int productId,
    required int rating,
  }) = _UpdateRating;
  const factory ReviewEvent.addImage({
    required int productId,
    required File image,
  }) = _AddImage;
  const factory ReviewEvent.removeImage({
    required int productId,
    required int index,
  }) = _RemoveImage;
  const factory ReviewEvent.pickImage({
    required int productId,
  }) = _PickImage;
  const factory ReviewEvent.initializeReviewForm({
    required List<int> productIds,
  }) = _InitializeReviewForm;
}
