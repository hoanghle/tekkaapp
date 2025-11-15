import 'dart:convert';
import 'package:http/http.dart';
import 'package:flutter/foundation.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import '../models/product/product_model.dart';

class HomeUsecases {
  static final HomeUsecases _singleton = HomeUsecases._internal();
  factory HomeUsecases() => _singleton;
  HomeUsecases._internal();

  Future<List<String>> getHomeBanners() async {
    try {
      final Response response =
      await ApiService().get(ApiUrls().apiGetHomeBanners());
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 &&
          responseData["success"] == true &&
          responseData["data"] != null) {
        final List<dynamic> list = responseData["data"];
        return list.map((e) => e["url"].toString()).toList();
      } else {
        debugPrint("getHomeBanners failed: ${response.body}");
        return [];
      }
    } catch (e) {
      debugPrint("Error at getHomeBanners usecase: $e");
      return [];
    }
  }

  Future<HomeProductResult> getHomeProducts({
    required int page,
    required int limit,
  }) async {
    try {
      final Response response = await ApiService().get(
        Uri.parse("${ApiUrls().apiGetHomeProducts()}?page=$page&limit=$limit"),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        final List<Product> products = (responseData["data"] as List)
            .map((e) => Product.fromJson({
          ...e,
          "imageUrl": e["image_url"],
          "sold": e["total_sold"],
          "rating": e["total_score"],
        }))
            .toList();

        final bool hasMore = responseData["hasMore"] ??
            (page * limit < (responseData["total"] ?? 0));

        return HomeProductResult(items: products, hasMore: hasMore);
      } else {
        debugPrint("getHomeProducts failed: ${response.body}");
        return const HomeProductResult(items: [], hasMore: false);
      }
    } catch (e) {
      debugPrint("Error at getHomeProducts usecase: $e");
      return const HomeProductResult(items: [], hasMore: false);
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiSearchProducts(query, 0), // categoryId = 0 để search tất cả
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        final List<Product> products = (responseData["data"] as List)
            .map((e) => Product.fromJson({
          ...e,
          "imageUrl": e["image_url"],
          "sold": e["total_sold"],
          "rating": e["total_score"],
        }))
            .toList();

        return products;
      } else {
        debugPrint("searchProducts failed: ${response.body}");
        return [];
      }
    } catch (e) {
      debugPrint("Error at searchProducts usecase: $e");
      return [];
    }
  }

}

class HomeProductResult {
  final List<Product> items;
  final bool hasMore;

  const HomeProductResult({
    required this.items,
    required this.hasMore,
  });
}
