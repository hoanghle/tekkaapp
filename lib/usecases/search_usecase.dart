import 'dart:convert';
import 'package:http/http.dart';
import 'package:flutter/foundation.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';

class SearchUsecases {
  static final SearchUsecases _singleton = SearchUsecases._internal();
  factory SearchUsecases() => _singleton;
  SearchUsecases._internal();

  Future<List<SearchSuggestion>> getSearchSuggestions({
    String query = "",
    int limit = 10,
  }) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetSearchSuggestions(query: query, limit: limit),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        final List<dynamic> data = responseData["data"] ?? [];
        return data.map((e) => SearchSuggestion.fromJson(e)).toList();
      } else {
        debugPrint("getSearchSuggestions failed: ${response.body}");
        return [];
      }
    } catch (e) {
      debugPrint("Error at getSearchSuggestions usecase: $e");
      return [];
    }
  }

  Future<List<UserSearchHistory>> getUserSearchHistory({
    int limit = 10,
  }) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetUserSearchHistory(limit: limit),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        final List<dynamic> data = responseData["data"] ?? [];
        return data.map((e) => UserSearchHistory.fromJson(e)).toList();
      } else {
        debugPrint("getUserSearchHistory failed: ${response.body}");
        return [];
      }
    } catch (e) {
      debugPrint("Error at getUserSearchHistory usecase: $e");
      return [];
    }
  }

  Future<bool> clearUserSearchHistory() async {
    try {
      final Response response = await ApiService().delete(
        ApiUrls().apiClearUserSearchHistory(),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        return true;
      } else {
        debugPrint("clearUserSearchHistory failed: ${response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Error at clearUserSearchHistory usecase: $e");
      return false;
    }
  }

  Future<List<TrendingSearch>> getTrendingSearches({
    int limit = 10,
    int days = 7,
  }) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetTrendingSearches(limit: limit, days: days),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        final List<dynamic> data = responseData["data"] ?? [];
        return data.map((e) => TrendingSearch.fromJson(e)).toList();
      } else {
        debugPrint("getTrendingSearches failed: ${response.body}");
        return [];
      }
    } catch (e) {
      debugPrint("Error at getTrendingSearches usecase: $e");
      return [];
    }
  }
}

class SearchSuggestion {
  final String query;
  final String type;
  final int? searchCount;
  final int? resultCount;
  final int? productId;
  final String? imageUrl;

  SearchSuggestion({
    required this.query,
    required this.type,
    this.searchCount,
    this.resultCount,
    this.productId,
    this.imageUrl,
  });

  factory SearchSuggestion.fromJson(Map<String, dynamic> json) {
    return SearchSuggestion(
      query: json['query'] ?? '',
      type: json['type'] ?? '',
      searchCount: json['search_count'],
      resultCount: json['result_count'],
      productId: json['product_id'],
      imageUrl: json['image_url'],
    );
  }
}

class UserSearchHistory {
  final String query;
  final DateTime searchedAt;

  UserSearchHistory({
    required this.query,
    required this.searchedAt,
  });

  factory UserSearchHistory.fromJson(Map<String, dynamic> json) {
    return UserSearchHistory(
      query: json['query'] ?? '',
      searchedAt: DateTime.parse(json['searched_at']),
    );
  }
}

class TrendingSearch {
  final String query;
  final int searchCount;

  TrendingSearch({
    required this.query,
    required this.searchCount,
  });

  factory TrendingSearch.fromJson(Map<String, dynamic> json) {
    return TrendingSearch(
      query: json['query'] ?? '',
      searchCount: json['search_count'] ?? 0,
    );
  }
}
