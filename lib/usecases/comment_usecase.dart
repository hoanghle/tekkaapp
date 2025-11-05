import 'dart:convert';

import 'package:http/http.dart';

import '../core/configs/api/api_urls.dart';
import '../core/services/api_service.dart';
import '../models/comment/comment_model.dart';

class CommentUseCase {
  static final CommentUseCase _singleton = CommentUseCase._internal();

  factory CommentUseCase() => _singleton;

  CommentUseCase._internal();

  Future<List<Comment>> getComments(int productId) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetComments(productId),
      );
      final Map<String, dynamic> responseData = json.decode(response.body);
      final List<dynamic> data = responseData['data'];
      return data.map((e) => Comment.fromJson(e)).toList();
    } catch (e) {
      print("Error at getComments usecase: $e");
      return [];
    }
  }

  Future<bool> createComment(int productId, String content) async {
    try {
      final Response response = await ApiService().post(
        ApiUrls().apiCreateComment(),
        {
          'product_id': productId,
          'content': content
        },
      );
      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData['success'];
    } catch (e) {
      print("Error at createComment usecase: $e");
      return false;
    }
  }

  Future<bool> deleteComment(int commentId) async {
    try {
      final Response response = await ApiService().delete(
        ApiUrls().apiDeleteComment(commentId),
      );
      final Map<String, dynamic> responseData = json.decode(response.body);
      return responseData['success'];
    } catch (e) {
      print("Error at deleteComment usecase: $e");
      return false;
    }
  }
}