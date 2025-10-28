import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import '../core/services/api_service.dart';
import '../models/attribute/attribute_model.dart';
import '../models/category/category_model.dart';
import '../models/product/product_model.dart';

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
  Future<List<Product>> getAllProducts() async {
    try {
      final Response response = await ApiService().get(ApiUrls().apiGetAllProducts());
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true && data["data"] != null) {
        final List<dynamic> list = data["data"];
        return list.map((e) => Product.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching products: $e");
      return [];
    }
  }

  Future<int?> createProduct({
    required String name,
    required int price,
    required int amount,
    required int discount,
    required String description,
    required int categoryId,
    required String image,
  }) async {
    try {
      final body = {
        "name": name,
        "price": price,
        "amount": amount,
        "discount": discount,
        "description": description,
        "category_id": categoryId,
        "image_url": image,
      };
      final Response response = await ApiService().post(ApiUrls().apiCreateProduct(), body);
      final data = json.decode(response.body);
      if(data["success"] == true && data["data"] != null){
        return data["data"]["id"];
      } else {
        return null;
      }

    } catch (e) {
      print("Error creating product: $e");
      return null;
    }
  }

  Future<bool> addAttributesToProduct({
    required int productId,
    required List<Map<String, dynamic>> attributes,
  }) async {
    try {
      final body = {
        "product_id": productId,
        "attributes": attributes,
      };

      final res = await ApiService().post(
        ApiUrls().apiAddAttributesToProduct(),
        body,
      );
      final data = json.decode(res.body);
      print("addAttributesToProduct response: $data");
      return data["success"] == true;
    } catch (e) {
      print("Error addAttributesToProduct: $e");
      return false;
    }
  }


  Future<List<Attribute>> getAttributesByCategory(int categoryId) async {
    try {
      final response = await ApiService().get(
        ApiUrls().apiGetAttributesByCategory(categoryId),
      );
      final Map<String, dynamic> data = json.decode(response.body);

      if (data["success"] == true && data["data"] != null) {
        return (data["data"] as List)
            .map((json) => Attribute.fromJson(json))
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at getAttributesByCategory: $e");
      return [];
    }
  }

  // Single create variant
  Future<bool> createVariant(
    int productId,
    String sku,
    int price,
    int amount,
    List<Map<String, dynamic>> options,
  ) async {
    try {
      final body = {
        "product_id": productId,
        "sku": sku,
        "price": price,
        "amount": amount,
        "options": options,
      };

      final response = await ApiService().post(
        ApiUrls().apiCreateVariant(),
        body,
      );

      final data = json.decode(response.body);
      return data["success"] == true;
    } catch (e) {
      print("Error at createVariant usecase: $e");
      return false;
    }
  }

  // Bulk create variants
  Future<bool> createVariantsBulk({
    required int productId,
    required List<Map<String, dynamic>> variants,
  }) async {
    try {
      final body = {
        "product_id": productId,
        "variants": variants,
      };

      print("📤 Sending bulk variants to API:");
      print(json.encode(body));

      final response = await ApiService().post(
        ApiUrls().apiCreateVariantsBulk(),
        body,
      );

      final data = json.decode(response.body);
      print("📥 Bulk variants response: $data");
      return data["success"] == true;
    } catch (e) {
      print("❌ Error at createVariantsBulk usecase: $e");
      return false;
    }
  }

  Future<Product?> getProductById(int productId) async {
    try {
      final response = await ApiService().get(
        ApiUrls().apiGetProductById(productId),
      );
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true && data["data"] != null) {
        return Product.fromJson(data["data"]);
      } else {
        return null;
      }
    } catch (e) {
      print("Error at getProductById usecase: $e");
      return null;
    }
  }

  Future<List<Product>> getProductsByCategory(int categoryId) async {
    try {
      final response = await ApiService().get(
        ApiUrls().apiGetProductsByCategory(categoryId),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        final List data = json['data'] ?? [];
        return data.map((e) => Product.fromJson(e)).toList();
      } else {
        debugPrint('getProductsByCategory failed: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('Error getProductsByCategory: $e');
      return [];
    }
  }

  Future<List<Product>> searchProducts({
    required String query,
    required int categoryId,
  }) async {
    try {
      final response = await ApiService().get(
        ApiUrls().apiSearchProducts(query, categoryId),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        
        if (json['success'] == true && json['data'] != null) {
          final List data = json['data'];
          print('🔍 Search found ${data.length} products for query: "$query"');
          return data.map((e) => Product.fromJson(e)).toList();
        }
        return [];
      } else {
        debugPrint('searchProducts failed: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('Error searchProducts: $e');
      return [];
    }
  }

  Future<String?> uploadImage(File imageFile) async {
    print('Bắt đầu uploadImage trong usecase');

    try {
      //final uri = Uri.parse('${ApiUrls.baseUrl}/api/upload/upload-image') ;
      final request = http.MultipartRequest('POST', ApiUrls().apiUploadImage());
      print('Đã tạo request: ${request.method} ${request.url}');

      final file = await http.MultipartFile.fromPath('image', imageFile.path);
      request.files.add(file);
      print('Đã thêm file vào request');

      print('Uploading image: ${imageFile.path}');

      final response = await request.send();
      print('Status code: ${response.statusCode}');

      final responseBody = await response.stream.bytesToString();
      print('Body: $responseBody');

      final data = json.decode(responseBody);
      if (data["success"] == true) {
        return data["url"];
      } else {
        debugPrint('uploadImage failed: ${data["message"]}');
        return null;
      }
    } catch (e) {
      print("Error at uploadImage usecase: $e");
      return null;
    }
  }

}