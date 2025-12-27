import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart';
import 'package:flutter/foundation.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/models/banner/banner_model.dart';

class BannerUsecases {
  static final BannerUsecases _singleton = BannerUsecases._internal();
  factory BannerUsecases() => _singleton;
  BannerUsecases._internal();

  Future<List<BannerModel>> getAllBanners() async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetAllBanners());
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 &&
          responseData["success"] == true &&
          responseData["data"] != null) {
        final List<dynamic> list = responseData["data"];
        return list.map((e) => BannerModel.fromJson(e)).toList();
      } else {
        debugPrint("getAllBanners failed: ${response.body}");
        return [];
      }
    } catch (e) {
      debugPrint("Error at getAllBanners usecase: $e");
      return [];
    }
  }

  Future<bool> createBanner({
    required String title,
    required File imageFile,
    required String type,
    String? linkValue,
    required int displayOrder,
  }) async {
    try {
      final request = MultipartRequest(
        'POST',
        ApiUrls().apiCreateBanner(),
      );

      request.fields['title'] = title;
      request.fields['type'] = type;
      if (linkValue != null) {
        request.fields['link_value'] = linkValue;
      }
      request.fields['display_order'] = displayOrder.toString();

      request.files.add(
        await MultipartFile.fromPath('image', imageFile.path),
      );

      final streamedResponse = await request.send();
      final response = await Response.fromStream(streamedResponse);
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 201 && responseData["success"] == true) {
        return true;
      } else {
        debugPrint("createBanner failed: ${response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Error at createBanner usecase: $e");
      return false;
    }
  }

  Future<bool> updateBanner({
    required int id,
    required String title,
    File? imageFile,
    required String type,
    String? linkValue,
    required int displayOrder,
  }) async {
    try {
      final request = MultipartRequest(
        'PUT',
        ApiUrls().apiUpdateBanner(id),
      );

      request.fields['title'] = title;
      request.fields['type'] = type;
      if (linkValue != null) {
        request.fields['link_value'] = linkValue;
      }
      request.fields['display_order'] = displayOrder.toString();

      if (imageFile != null) {
        request.files.add(
          await MultipartFile.fromPath('image', imageFile.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await Response.fromStream(streamedResponse);
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        return true;
      } else {
        debugPrint("updateBanner failed: ${response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Error at updateBanner usecase: $e");
      return false;
    }
  }

  Future<bool> deleteBanner(int id) async {
    try {
      final Response response =
          await ApiService().delete(ApiUrls().apiDeleteBanner(id));
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        return true;
      } else {
        debugPrint("deleteBanner failed: ${response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Error at deleteBanner usecase: $e");
      return false;
    }
  }

  Future<bool> toggleActive(int id) async {
    try {
      final Response response =
          await ApiService().put(ApiUrls().apiToggleBannerActive(id), {});
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        return true;
      } else {
        debugPrint("toggleActive failed: ${response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Error at toggleActive usecase: $e");
      return false;
    }
  }

  Future<bool> reorderBanners(List<Map<String, dynamic>> bannerOrders) async {
    try {
      final Response response = await ApiService().put(
        ApiUrls().apiReorderBanners(),
        {'banners': bannerOrders},
      );
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData["success"] == true) {
        return true;
      } else {
        debugPrint("reorderBanners failed: ${response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Error at reorderBanners usecase: $e");
      return false;
    }
  }
}
