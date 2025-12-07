import 'dart:convert';
import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import '../models/product/product_model.dart';

class FavoriteUsecase {
  static final FavoriteUsecase _singleton = FavoriteUsecase._internal();
  factory FavoriteUsecase() => _singleton;
  FavoriteUsecase._internal();

  /// Thêm sản phẩm vào danh sách yêu thích
  Future<bool> addToFavorites(int productId) async {
    try {
      final Response response = await ApiService().post(
        ApiUrls().apiAddToFavorites(),
        {"productId": productId},
      );
      
      final Map<String, dynamic> data = json.decode(response.body);
      
      if (response.statusCode == 201 || data["message"]?.contains("successfully") == true) {
        return true;
      } else if (response.statusCode == 400 && data["message"]?.contains("already") == true) {
        // Sản phẩm đã có trong favorites
        return true;
      }
      
      return false;
    } catch (e) {
      print("Error at addToFavorites usecase: $e");
      rethrow;
    }
  }

  /// Xóa sản phẩm khỏi danh sách yêu thích
  Future<bool> removeFromFavorites(int productId) async {
    try {
      final Response response = await ApiService().delete(
        ApiUrls().apiRemoveFromFavorites(productId),
      );
      
      final Map<String, dynamic> data = json.decode(response.body);
      
      if (response.statusCode == 200 || data["message"]?.contains("successfully") == true) {
        return true;
      }
      
      return false;
    } catch (e) {
      print("Error at removeFromFavorites usecase: $e");
      rethrow;
    }
  }

  /// Lấy danh sách sản phẩm yêu thích của user
  Future<List<Product>> getUserFavorites() async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetUserFavorites(),
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => Product.fromJson(item)).toList();
      } else {
        throw Exception("Không thể tải danh sách yêu thích");
      }
    } catch (e) {
      print("Error at getUserFavorites usecase: $e");
      rethrow;
    }
  }
}
