import 'dart:convert';
import 'package:http/http.dart';
import 'package:flutter/foundation.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import '../models/product/product_model.dart';
import '../models/banner/banner_model.dart';

class HomeUsecases {
  static final HomeUsecases _singleton = HomeUsecases._internal();
  factory HomeUsecases() => _singleton;
  HomeUsecases._internal();

  Future<List<BannerModel>> getHomeBanners() async {
    try {
      final Response response =
      await ApiService().get(ApiUrls().apiGetHomeBanners());
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 &&
          responseData["success"] == true &&
          responseData["data"] != null) {
        final List<dynamic> list = responseData["data"];
        return list.map((e) => BannerModel.fromJson(e)).toList();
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
            .map((e) => Product.fromJson(e))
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

  Future<List<Product>> searchProducts(String query, {int page = 1, int limit = 20, int? categoryId}) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetProductsPagination(
          page: page,
          limit: limit,
          search: query,
          categoryId: categoryId,
        ),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        final List<Product> products = (responseData["data"] as List)
            .map((e) => Product.fromJson(e))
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
