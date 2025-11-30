import 'dart:convert';
import 'package:http/http.dart';
import '../core/configs/api/api_urls.dart';
import '../core/services/api_service.dart';
import '../models/statistics/monthly_revenue.dart';
import '../models/statistics/product_amount.dart';
import '../models/statistics/top_product.dart';
import '../models/statistics/order_status_stats.dart';
import '../models/statistics/product_sales.dart';

class StatisticsUseCase {
  static final StatisticsUseCase _singleton = StatisticsUseCase._internal();
  factory StatisticsUseCase() => _singleton;
  StatisticsUseCase._internal();

  Future<List<MonthlyRevenue>> getRevenueByYear(int year) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetRevenueByYear(year),
      );
      
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (responseData['success'] == true && responseData['data'] != null) {
        final List<dynamic> data = responseData['data'];
        return data.map((e) => MonthlyRevenue.fromJson(e)).toList();
      }
      
      return [];
    } catch (e) {
      print("Error at getRevenueByYear usecase: $e");
      return [];
    }
  }

  Future<ProductAmount?> getInventoryByCategory(int categoryId) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetInventoryByCategory(categoryId),
      );
      
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (responseData['success'] == true && responseData['data'] != null) {
        return ProductAmount.fromJson(responseData['data']);
      }
      
      return null;
    } catch (e, stackTrace) {
      print("Error at getInventoryByCategory usecase: $e");
      print("StackTrace: $stackTrace");
      return null;
    }
  }

  Future<List<TopProduct>> getTopProducts({int limit = 5}) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetTopProducts(limit: limit),
      );
      
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (responseData['success'] == true && responseData['data'] != null) {
        final List<dynamic> data = responseData['data'];
        return data.map((e) => TopProduct.fromJson(e)).toList();
      }
      
      return [];
    } catch (e) {
      print("Error at getTopProducts usecase: $e");
      return [];
    }
  }

  /// range: "all" | "today" | "this_week" | "this_month" | "this_year"
  Future<OrderStatusStats?> getOrderStatusStats({String range = "all"}) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetOrderStatusStats(range: range),
      );
      
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (responseData['success'] == true && responseData['data'] != null) {
        return OrderStatusStats.fromJson(responseData['data']);
      }
      
      return null;
    } catch (e) {
      print("Error at getOrderStatusStats usecase: $e");
      return null;
    }
  }
  Future<ProductSales?> getMonthlyProductStats({
    int? year,
    int? month,
  }) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetMonthlyProductStats(year: year, month: month),
      );
      
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (responseData['success'] == true && responseData['data'] != null) {
        return ProductSales.fromJson(responseData['data']);
      }
      
      return null;
    } catch (e) {
      print("Error at getMonthlyProductStats usecase: $e");
      return null;
    }
  }
}