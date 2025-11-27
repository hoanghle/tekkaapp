import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart';
import '../core/configs/api/api_urls.dart';
import '../core/services/api_service.dart';
import '../models/product_review/product_review_model.dart';
import '../models/product_review/review_stats_model.dart';

class ReviewUseCase {
  static final ReviewUseCase _singleton = ReviewUseCase._internal();
  factory ReviewUseCase() => _singleton;
  ReviewUseCase._internal();

  Future<Map<String, dynamic>> getReviewsByProduct(
    int productId, {
    int page = 1,
    int limit = 10,
    int? rating,
  }) async {
    try {
      final uri = ApiUrls().apiGetReviewsByProduct(productId).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': limit.toString(),
          if (rating != null) 'rating': rating.toString(),
        },
      );

      final Response response = await ApiService().get(uri);
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (responseData['success'] != true) {
        throw Exception(responseData['message'] ?? 'Failed to get reviews');
      }

      final List<dynamic> data = responseData['data'];
      
      final List<ProductReview> reviews = [];
      for (var item in data) {
        try {
          reviews.add(ProductReview.fromJson(item));
        } catch (e, stackTrace) {
          print('Review data: $item');
          print('Stack trace: $stackTrace');
        }
      }

      return {
        'reviews': reviews,
        'pagination': responseData['pagination'],
      };
    } catch (e) {
      print("Error at getReviewsByProduct usecase: $e");
      return {
        'reviews': <ProductReview>[],
        'pagination': {
          'total': 0,
          'page': 1,
          'limit': limit,
          'totalPages': 0,
          'hasMore': false,
        },
      };
    }
  }

  Future<ReviewStats?> getReviewStars(int productId) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetReviewStars(productId),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (responseData['success'] != true) {
        return null;
      }

      return ReviewStats.fromJson(responseData);
    } catch (e) {
      print("Error at getReviewStars usecase: $e");
      return null;
    }
  }

  Future<bool> checkReviewed({
    required int orderId,
    required int productId,
  }) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiCheckReviewed(orderId: orderId, productId: productId),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Check reviewed timeout');
        },
      );

      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData['reviewed'] ?? false;
    } catch (e) {
      print("Error at checkReviewed usecase: $e");
      rethrow;
    }
  }

  Future<ProductReview?> createReview({
    required int productId,
    required int orderId,
    required int rating,
    required String content,
    List<String>? images,
  }) async {
    try {
      final body = {
        'orderId': orderId,
        'rating': rating,
        'content': content,
        if (images != null && images.isNotEmpty) 'images': images,
      };

      final Response response = await ApiService().post(
        ApiUrls().apiCreateReview(productId),
        body,
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (responseData['success'] != true) {
        throw Exception(responseData['message'] ?? 'Failed to create review');
      }

      if (responseData['data'] != null) {
        return ProductReview.fromJson(responseData['data']);
      }

      return null;
    } catch (e) {
      print("Error at createReview usecase: $e");
      rethrow;
    }
  }

  Future<bool> toggleLikeReview(int reviewId) async {
    try {
      final Response response = await ApiService().post(
        ApiUrls().apiToggleLikeReview(reviewId),
        {},
      );

      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData['success'] ?? false;
    } catch (e) {
      print("Error at toggleLikeReview usecase: $e");
      return false;
    }
  }

  Future<bool> deleteReview(int reviewId) async {
    try {
      final Response response = await ApiService().put(
        ApiUrls().apiDeleteReview(reviewId),
        {},
      );

      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData['success'] ?? false;
    } catch (e) {
      print("Error at deleteReview usecase: $e");
      return false;
    }
  }

  Future<bool> adminHideReview(int reviewId) async {
    try {
      final Response response = await ApiService().put(
        ApiUrls().apiAdminHideReview(reviewId),
        {},
      );

      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData['success'] ?? false;
    } catch (e) {
      print("Error at adminHideReview usecase: $e");
      return false;
    }
  }
}
