import 'dart:convert';
import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import '../models/cart/cart_item_model.dart';

class CartUsecases {
  static final CartUsecases _singleton = CartUsecases._internal();
  factory CartUsecases() => _singleton;
  CartUsecases._internal();

  Future<List<CartItem>> getCart(int userId) async {
    try {
      final Response response = await ApiService().get(ApiUrls().apiGetCart(userId));
      final Map<String, dynamic> data = json.decode(response.body);

      if (data["success"] == true && data["data"]?["items"] != null) {
        final List items = data["data"]["items"];
        return items.map((e) => CartItem.fromJson(e)).toList();
      } else {
        throw Exception(data["message"] ?? "Không thể tải giỏ hàng");
      }
    } catch (e) {
      print("Error at getCart usecase: $e");
      rethrow;
    }
  }

  Future<bool> addToCart({
    required int productId,
    int? variantId,
    required int quantity,
    required int userId,
  }) async {
    try {
      final payload = {
        "user_id": userId,
        "product_id": productId,
        if (variantId != null) "variant_id": variantId,
        "quantity": quantity,
      };
      
      print("🛒 Adding to cart - Payload: $payload");
      
      final Response response = await ApiService().post(
        ApiUrls().apiAddToCart(),
        payload,
      );
      
      print("🛒 Response status: ${response.statusCode}");
      print("🛒 Response body: ${response.body}");
      
      final Map<String, dynamic> data = json.decode(response.body);
      final success = data["success"] == true;
      
      print("🛒 Add to cart success: $success");
      
      return success;
    } catch (e) {
      print("❌ Error at addToCart usecase: $e");
      rethrow;
    }
  }

  Future<bool> updateQuantity({
    required int itemId,
    required int quantity,
  }) async {
    try {
      final Response response = await ApiService().put(
        ApiUrls().apiUpdateQuantity(),
        {
          "item_id": itemId,
          "quantity": quantity,
        },
      );
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"] == true;
    } catch (e) {
      print("Error at updateQuantity usecase: $e");
      rethrow;
    }
  }

  Future<bool> removeItem(int itemId) async {
    try {
      final Response response = await ApiService().delete(
        ApiUrls().apiDeleteCartItem(itemId),
      );
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"] == true;
    } catch (e) {
      print("Error at removeItem usecase: $e");
      rethrow;
    }
  }
}
