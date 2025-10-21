import 'dart:convert';
import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import '../core/services/api_service.dart';
import '../models/attribute/attribute_model.dart';
import '../models/category/category_model.dart';

class CategoryUsecases {
  static final CategoryUsecases _singleton = CategoryUsecases._internal();
  factory CategoryUsecases() => _singleton;
  CategoryUsecases._internal();

  Future<List<Category>> getAllCategories() async {
    try {
      final Response response = await ApiService().get(ApiUrls().apiGetAllCategories());
      final Map<String, dynamic> responseData  = json.decode(response.body);
      final List<dynamic> data = responseData['data'];

      if (data.isEmpty){
        return [];
      } else {
        return data.map((e) => Category.fromJson(e)).toList();
      }

    } catch (e) {
      print("Error at get all categories usecase: $e");
      return [];
    }
  }

  Future<int?> createCategory(Map<String, dynamic> body) async {
    try {
      final Response response =
      await ApiService().post(ApiUrls().apiCreateCategory(), body);
      final Map<String, dynamic> data = json.decode(response.body);

      if (data["success"] == true) {
        print("Create category success: ${data["message"]}");
        return data["data"]["id"];
      } else {
        print("Error creating category: ${data["message"]}");
        return null;
      }
    } catch (e) {
      print("Error at create category usecase: $e");
      return null;
    }
  }

  // Future<bool> updateCategory({
  //   required int categoryId,
  //   required String name,
  //   List<int>? attributeIds,
  // }) async {
  //   final bodyRequest = {
  //     "name": name,
  //     "attribute_ids": attributeIds ?? [],
  //   };
  //
  //   try {
  //     final Response response = await ApiService().put(
  //       ApiUrls().apiUpdateCategory(categoryId),
  //       bodyRequest,
  //     );
  //
  //     final Map<String, dynamic> data = json.decode(response.body);
  //     return data["success"] == true;
  //   } catch (e) {
  //     print("Error updating category: $e");
  //     return false;
  //   }
  // }

  Future<bool> deleteCategory(int categoryId) async {
    try {
      final Response response =
      await ApiService().delete(ApiUrls().apiDeleteCategory(categoryId));

      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"] == true;
    } catch (e) {
      print("Error deleting category: $e");
      return false;
    }
  }

  Future<List<Attribute>> getAllAttributes() async {
    try {
      final Response response = await ApiService().get(ApiUrls().apiGetAllAttributes());
      final Map<String, dynamic> responseData = json.decode(response.body);
      final List<dynamic> data = responseData['data'];

      return data.map((e) => Attribute.fromJson(e)).toList();
    } catch (e) {
      print("Error fetching attributes: $e");
      rethrow;
    }
  }
  Future<bool> addAttribute(int categoryId, List<int> attributeIds) async {
    try {
      final body = {
        "category_id": categoryId,
        "attribute_ids": attributeIds,
      };
      final Response response = await ApiService().post(
        ApiUrls().apiAddAttributeToCategory(),
        body,
      );
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        print("Add attributes success: ${data["message"]}");
        return true;
      } else {
        print("Add attributes failed: ${data["message"]}");
        return false;
      }
    } catch (e) {
      print("Error at addAttribute usecase: $e");
      return false;
    }
  }
  // Future<bool> checkCategoryName(String name) async {
  //   try {
  //     final Response response = await ApiService().get(
  //       ApiUrls().apiCheckCategoryName(name),
  //     );
  //     final Map<String, dynamic> data = json.decode(response.body);
  //     return data["exists"] == true;
  //   } catch (e) {
  //     print("Error at check category name usecase: $e");
  //     return false;
  //   }
  // }

}