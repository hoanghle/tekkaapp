import 'dart:convert';

import 'package:http/http.dart';

import '../core/configs/api/api_urls.dart';
import '../core/services/api_service.dart';
import '../models/product_comment/comment_model.dart';

class CommentUseCase {
  static final CommentUseCase _singleton = CommentUseCase._internal();

  factory CommentUseCase() => _singleton;

  CommentUseCase._internal();

  Future<Map<String, dynamic>> getComments(
    int productId, {
    int page = 1,
    int limit = 3,
  }) async {
    try {
      final uri = ApiUrls().apiGetComments(productId).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );
      
      final Response response = await ApiService().get(uri);
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      final List<dynamic> data = responseData['data'];
      final List<Comment> comments = data.map((e) => Comment.fromJson(e)).toList();
      
      return {
        'comments': comments,
        'pagination': responseData['pagination'],
      };
    } catch (e) {
      print("Error at getComments usecase: $e");
      return {
        'comments': <Comment>[],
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

  Future<Comment?> createComment(
    int productId,
    String content, {
    int? parentId,
  }) async {
    try {
      final body = {
        'content': content,
        if (parentId != null) 'parentId': parentId,
      };
      
      final Response response = await ApiService().post(
        ApiUrls().apiCreateComment(productId),
        body,
      );
      
      final Map<String, dynamic> responseData = json.decode(response.body);
      final success = responseData['success'] ?? false;
      
      if (success && responseData['data'] != null) {
        return Comment.fromJson(responseData['data']);
      }
      
      return null;
    } catch (e) {
      print("=== ERROR at createComment usecase ===");
      print("Error: $e");
      return null;
    }
  }

  Future<bool> deleteComment(int commentId) async {
    try {
      final Response response = await ApiService().put(
        ApiUrls().apiDeleteComment(commentId),
        {},
      );
      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData['success'];
    } catch (e) {
      print("Error at deleteComment usecase: $e");
      return false;
    }
  }
}