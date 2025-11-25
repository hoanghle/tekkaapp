import 'dart:convert';
import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import '../models/order/order_model.dart';

class OrderUsecases {
  static final OrderUsecases _singleton = OrderUsecases._internal();
  factory OrderUsecases() => _singleton;
  OrderUsecases._internal();

  Future<Map<String, dynamic>> createOrder({
    required int userId,
    required String userName,
    required String userPhone,
    required String userAddress,
    required String payment,
    String? userNote,
    required List<Map<String, dynamic>> items,
    Map<String, dynamic>? voucher,
  }) async {
    try {
      final payload = {
        "user_id": userId,
        "user_name": userName,
        "user_phone": userPhone,
        "user_address": userAddress,
        "payment": payment,
        "user_note": userNote,
        "items": items,
        if (voucher != null) "voucher": voucher,
      };

      final Response response =
      await ApiService().post(ApiUrls().apiCreateOrder(), payload);

      final Map<String, dynamic> data = json.decode(response.body);

      if (data["success"] == true) {
        return data;
      } else {
        throw Exception(data["message"] ?? "Không thể tạo đơn hàng");
      }
    } catch (e) {
      print("Error at createOrder usecase: $e");
      rethrow;
    }
  }

  Future<List<Order>> getOrdersByUser(int userId) async {
    try {
      final Response response =
      await ApiService().get(ApiUrls().apiGetOrdersByUser(userId));
      final Map<String, dynamic> data = json.decode(response.body);

      if (data["success"] == true && data["data"] != null) {
        final List orders = data["data"];
        return orders.map((e) => Order.fromJson(e)).toList();
      } else {
        throw Exception(data["message"] ?? "Không thể tải đơn hàng");
      }
    } catch (e) {
      print("Error at getOrdersByUser usecase: $e");
      rethrow;
    }
  }

  Future<List<Order>> getAllOrders() async {
    try {
      final Response response =
      await ApiService().get(ApiUrls().apiGetAllOrders());
      final Map<String, dynamic> data = json.decode(response.body);

      if (data["success"] == true && data["data"] != null) {
        final List orders = data["data"];
        return orders.map((e) => Order.fromJson(e)).toList();
      } else {
        throw Exception(data["message"] ?? "Không thể tải danh sách đơn hàng");
      }
    } catch (e) {
      print("Error at getAllOrders usecase: $e");
      rethrow;
    }
  }

  Future<bool> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    try {
      final Response response = await ApiService().put(
        ApiUrls().apiUpdateOrderStatus(orderId),
        {"status": status},
      );
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"] == true;
    } catch (e) {
      print("Error at updateOrderStatus usecase: $e");
      rethrow;
    }
  }

  Future<void> cancelOrder(int orderId) async {
    try {
      final Response response = await ApiService().put(
        ApiUrls().apiCancelOrder(orderId),
        {},
      );
      final Map<String, dynamic> data = json.decode(response.body);
      
      if (data["success"] != true) {
        throw Exception(data["message"] ?? "Không thể hủy đơn hàng");
      }
    } catch (e) {
      print("Error at cancelOrder usecase: $e");
      rethrow;
    }
  }

  Future<void> userConfirmReceived({required int orderId}) async {
    try {
      final Response response = await ApiService().put(
        ApiUrls().apiUserConfirmReceived(orderId),
        {},
      );
      final Map<String, dynamic> data = json.decode(response.body);
      
      if (data["success"] != true) {
        throw Exception(data["message"] ?? "Không thể xác nhận đã nhận hàng");
      }
    } catch (e) {
      print("Error at userConfirmReceived usecase: $e");
      rethrow;
    }
  }

  // Admin
  Future<Map<String, dynamic>> adminUpdateOrderStatus({
    required int orderId,
    required String status,
    String? cancelReason,
  }) async {
    try {
      final payload = {
        "status": status,
        if (cancelReason != null) "cancel_reason": cancelReason,
      };
      
      final Response response = await ApiService().put(
        ApiUrls().apiAdminUpdateOrderStatus(orderId),
        payload,
      );
      final Map<String, dynamic> data = json.decode(response.body);
      
      if (data["success"] == true) {
        return data;
      } else {
        throw Exception(data["message"] ?? "Không thể cập nhật trạng thái");
      }
    } catch (e) {
      print("Error at adminUpdateOrderStatus usecase: $e");
      rethrow;
    }
  }

  Future<Order> getDetailedOrderById(int orderId) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetOrderById(orderId),
      );
      final Map<String, dynamic> data = json.decode(response.body);
      
      if (data["success"] == true && data["data"] != null) {
        return Order.fromJson(data["data"]);
      } else {
        throw Exception(data["message"] ?? "Không thể tải chi tiết đơn hàng");
      }
    } catch (e) {
      print("Error at getDetailedOrderById usecase: $e");
      rethrow;
    }
  }
}
