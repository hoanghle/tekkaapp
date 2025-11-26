import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/services/session_data.dart';
import '../../../../models/product_review/product_review_like_model.dart';
import '../../../../models/product_review/product_review_model.dart';
import '../../../../usecases/category_usecase.dart';
import '../../../../usecases/review_usecase.dart';

part 'review_event.dart';
part 'review_state.dart';
part 'review_bloc.freezed.dart';

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final ReviewUseCase _useCase = ReviewUseCase();
  final CategoryUsecases _categoryUsecases = CategoryUsecases();
  final ImagePicker _picker = ImagePicker();
  final Map<int, ReviewFormData> _formData = {};

  ReviewBloc() : super(const ReviewState.initial()) {
    on<_GetReviews>(_handleGetReviews);
    on<_LoadMore>(_handleLoadMore);
    on<_CreateReview>(_handleCreateReview);
    on<_ToggleLike>(_handleToggleLike);
    on<_DeleteReview>(_handleDeleteReview);
    on<_FilterByRating>(_handleFilterByRating);
    on<_CheckReviewed>(_handleCheckReviewed);
    on<_LoadOrderReviews>(_handleLoadOrderReviews);
    on<_UploadImages>(_handleUploadImages);
    on<_InitializeReviewForm>(_handleInitializeReviewForm);
    on<_UpdateRating>(_handleUpdateRating);
    on<_PickImage>(_handlePickImage);
    on<_AddImage>(_handleAddImage);
    on<_RemoveImage>(_handleRemoveImage);
  }

  Future<void> _handleGetReviews(
      _GetReviews event,
      Emitter<ReviewState> emit,
      ) async {
    emit(const ReviewState.loading());

    try {
      final res = await _useCase.getReviewsByProduct(
        event.productId,
        page: 1,
        limit: 10,
        rating: event.rating,
      );

      emit(
        ReviewState.loaded(
          reviews: res['reviews'],
          page: 1,
          limit: 10,
          totalPages: res['pagination']['totalPages'],
          hasMore: res['pagination']['hasMore'],
          currentRatingFilter: event.rating,
        ),
      );
    } catch (e) {
      emit(ReviewState.error('Lỗi khi tải đánh giá: $e'));
    }
  }

  Future<void> _handleLoadMore(
      _LoadMore event,
      Emitter<ReviewState> emit,
      ) async {
    final current = state;
    if (current is! Loaded) return;
    if (!current.hasMore) return;

    final nextPage = current.page + 1;

    try {
      final res = await _useCase.getReviewsByProduct(
        event.productId,
        page: nextPage,
        limit: 10,
        rating: event.rating,
      );

      emit(
        current.copyWith(
          reviews: [...current.reviews, ...res['reviews']],
          page: nextPage,
          hasMore: res['pagination']['hasMore'],
        ),
      );
    } catch (e) {
      print('Error loading more reviews: $e');
    }
  }

  Future<void> _handleCreateReview(
      _CreateReview event,
      Emitter<ReviewState> emit,
      ) async {
    if (event.content.trim().isEmpty) {
      emit(const ReviewState.error('Vui lòng nhập nội dung đánh giá'));
      return;
    }

    emit(const ReviewState.loading());

    try {
      final newReview = await _useCase.createReview(
        productId: event.productId,
        orderId: event.orderId,
        rating: event.rating,
        content: event.content,
        images: event.images ?? [],
      );

      if (newReview == null) {
        emit(const ReviewState.error('Không thể tạo đánh giá'));
        return;
      }

      emit(ReviewState.reviewCreated(newReview));

      if (state is Loaded) {
        final current = state as Loaded;
        emit(
          current.copyWith(
            reviews: [newReview, ...current.reviews],
          ),
        );
      }
    } catch (e) {
      emit(ReviewState.error('Lỗi khi tạo đánh giá: $e'));
    }
  }

  Future<void> _handleToggleLike(
      _ToggleLike event,
      Emitter<ReviewState> emit,
      ) async {
    try {
      final success = await _useCase.toggleLikeReview(event.reviewId);

      if (!success) return;

      if (state is! Loaded) return;
      final current = state as Loaded;

      final updatedReviews = current.reviews.map((review) {
        if (review.id == event.reviewId) {
          final currentUserId = SessionData.mine?.id;
          final isLiked = review.likes.any((like) => like.userId == currentUserId);
          
          final newLikesCount = isLiked 
              ? review.likesCount - 1
              : review.likesCount + 1;
          
          final newLikes = isLiked
              ? review.likes.where((like) => like.userId != currentUserId).toList()
              : [...review.likes, ProductReviewLike(userId: currentUserId!)];
          
          return review.copyWith(
            likesCount: newLikesCount,
            likes: newLikes,
          );
        }
        return review;
      }).toList();

      emit(current.copyWith(reviews: updatedReviews));
    } catch (e) {
      print('Error toggling like: $e');
    }
  }

  Future<void> _handleDeleteReview(
      _DeleteReview event,
      Emitter<ReviewState> emit,
      ) async {
    try {
      final success = await _useCase.deleteReview(event.reviewId);

      if (!success) {
        emit(const ReviewState.error('Không thể xóa đánh giá'));
        return;
      }

      if (state is! Loaded) return;
      final current = state as Loaded;

      final updatedReviews = current.reviews
          .where((review) => review.id != event.reviewId)
          .toList();

      emit(current.copyWith(reviews: updatedReviews));
    } catch (e) {
      emit(ReviewState.error('Lỗi khi xóa đánh giá: $e'));
    }
  }

  Future<void> _handleFilterByRating(
      _FilterByRating event,
      Emitter<ReviewState> emit,
      ) async {
    emit(const ReviewState.loading());

    try {
      final res = await _useCase.getReviewsByProduct(
        event.productId,
        page: 1,
        limit: 10,
        rating: event.rating,
      );

      emit(
        ReviewState.loaded(
          reviews: res['reviews'],
          page: 1,
          limit: 10,
          totalPages: res['pagination']['totalPages'],
          hasMore: res['pagination']['hasMore'],
          currentRatingFilter: event.rating,
        ),
      );
    } catch (e) {
      emit(ReviewState.error('Lỗi khi lọc đánh giá: $e'));
    }
  }

  Future<void> _handleCheckReviewed(
      _CheckReviewed event,
      Emitter<ReviewState> emit,
      ) async {
    try {
      final isReviewed = await _useCase.checkReviewed(
        orderId: event.orderId,
        productId: event.productId,
      );

      emit(ReviewState.reviewChecked(
        productId: event.productId,
        isReviewed: isReviewed,
      ));
    } catch (e) {
      emit(ReviewState.error('Lỗi khi kiểm tra đánh giá: $e'));
    }
  }

  Future<void> _handleLoadOrderReviews(
      _LoadOrderReviews event,
      Emitter<ReviewState> emit,
      ) async {
    emit(const ReviewState.loading());

    try {
      final Map<int, bool> reviewedStatus = {};

      for (final productId in event.productIds) {
        final isReviewed = await _useCase.checkReviewed(
          orderId: event.orderId,
          productId: productId,
        );
        reviewedStatus[productId] = isReviewed;
      }

      emit(ReviewState.orderReviewsLoaded(reviewedStatus: reviewedStatus));
    } catch (e) {
      emit(ReviewState.error('Lỗi khi tải trạng thái đánh giá: $e'));
    }
  }

  Future<void> _handleUploadImages(
      _UploadImages event,
      Emitter<ReviewState> emit,
      ) async {
    try {
      final List<String> imageUrls = [];

      for (final file in event.imageFiles) {
        if (file is File) {
          final url = await _categoryUsecases.uploadImage(file);
          if (url != null) {
            imageUrls.add(url);
          }
        }
      }

      emit(ReviewState.imagesUploaded(imageUrls: imageUrls));
    } catch (e) {
      emit(ReviewState.error('Lỗi khi upload ảnh: $e'));
    }
  }

  void _handleInitializeReviewForm(
      _InitializeReviewForm event,
      Emitter<ReviewState> emit,
      ) {
    for (final productId in event.productIds) {
      _formData[productId] = ReviewFormData();
    }
    emit(ReviewState.formUpdated(formData: Map.from(_formData)));
  }

  void _handleUpdateRating(
      _UpdateRating event,
      Emitter<ReviewState> emit,
      ) {
    final current = _formData[event.productId];
    if (current != null) {
      _formData[event.productId] = current.copyWith(rating: event.rating);
      emit(ReviewState.formUpdated(formData: Map.from(_formData)));
    }
  }

  Future<void> _handlePickImage(
      _PickImage event,
      Emitter<ReviewState> emit,
      ) async {
    final current = _formData[event.productId];
    if (current == null) return;

    if (current.images.length >= 3) {
      emit(const ReviewState.imagePickError('Chỉ được chọn tối đa 3 ảnh'));
      return;
    }

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        final updatedImages = [...current.images, File(image.path)];
        _formData[event.productId] = current.copyWith(images: updatedImages);
        emit(ReviewState.formUpdated(formData: Map.from(_formData)));
      }
    } catch (e) {
      emit(const ReviewState.imagePickError('Không thể chọn ảnh'));
    }
  }

  void _handleAddImage(
      _AddImage event,
      Emitter<ReviewState> emit,
      ) {
    final current = _formData[event.productId];
    if (current != null) {
      final updatedImages = [...current.images, event.image];
      _formData[event.productId] = current.copyWith(images: updatedImages);
      emit(ReviewState.formUpdated(formData: Map.from(_formData)));
    }
  }

  void _handleRemoveImage(
      _RemoveImage event,
      Emitter<ReviewState> emit,
      ) {
    final current = _formData[event.productId];
    if (current != null) {
      final updatedImages = List<File>.from(current.images);
      updatedImages.removeAt(event.index);
      _formData[event.productId] = current.copyWith(images: updatedImages);
      emit(ReviewState.formUpdated(formData: Map.from(_formData)));
    }
  }
}

