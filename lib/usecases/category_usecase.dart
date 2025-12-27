import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/constants/numbers.dart';
import 'package:tekka_flutter_project/models/ai_agent/product_compare_response.dart';
import 'package:tekka_flutter_project/models/product/product_update_status_response.dart';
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
      final Response response =
          await ApiService().get(ApiUrls().apiGetAllCategories());
      final Map<String, dynamic> responseData = json.decode(response.body);
      final List<dynamic> data = responseData['data'];

      if (data.isEmpty) {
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
        return data["data"]["id"];
      } else {
        return null;
      }
    } catch (e) {
      print("Error at create category usecase: $e");
      return null;
    }
  }

  Future<int?> createFullCategory({
    required String name,
    String? imageUrl,
    int? parentId,
    required List<int> attributeIds,
  }) async {
    try {
      final body = {
        "name": name,
        "image_url": imageUrl ?? "https://via.placeholder.com/150",
        "parent_id": parentId,
        "attribute_ids": attributeIds,
      };

      final Response response =
          await ApiService().post(ApiUrls().apiCreateFullCategory(), body);

      final Map<String, dynamic> data = json.decode(response.body);

      if (data["success"] == true) {
        return data["data"]["id"];
      } else {
        return null;
      }
    } catch (e) {
      print("Error at createFullCategory usecase: $e");
      return null;
    }
  }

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

  Future<List<Attribute>> getAllAttributes({String? search}) async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetAllAttributes(search: search ?? ""));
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
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Error at addAttribute usecase: $e");
      return false;
    }
  }

  Future<List<Product>> getAllProducts() async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetProductsPagination(
            page: 1,
            limit: 1000, // Lấy nhiều để đủ cho selection
            search: "",
          ));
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
      final Response response =
          await ApiService().post(ApiUrls().apiCreateProduct(), body);
      final data = json.decode(response.body);
      if (data["success"] == true && data["data"] != null) {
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
        final attributes = (data["data"] as List)
            .map((json) => Attribute.fromJson(json))
            .toList();
        return attributes;
      } else {
        print('API returned success=false or data=null');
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
    List<Map<String, dynamic>> options, {
    String? imageUrl,
  }) async {
    try {
      final body = {
        "product_id": productId,
        "sku": sku,
        "price": price,
        "amount": amount,
        "options": options,
        if (imageUrl != null) "image_url": imageUrl,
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

  Future<bool> createVariantsBulk({
    required int productId,
    required List<Map<String, dynamic>> variants,
  }) async {
    try {
      final body = {
        "product_id": productId,
        "variants": variants,
      };

      final response = await ApiService().post(
        ApiUrls().apiCreateVariantsBulk(),
        body,
      );

      final data = json.decode(response.body);
      return data["success"] == true;
    } catch (e) {
      print("Error at createVariantsBulk usecase: $e");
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
    try {
      final request = http.MultipartRequest('POST', ApiUrls().apiUploadImage());

      final file = await http.MultipartFile.fromPath('image', imageFile.path);
      request.files.add(file);

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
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

  Future<bool> updateProduct({
    required int id,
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

      final Response response = await ApiService().put(
        ApiUrls().apiUpdateProduct(id),
        body,
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        print("Update product success: ${data["message"]}");
        return true;
      } else {
        print("Update product failed: ${data["message"]}");
        return false;
      }
    } catch (e) {
      print("Error at updateProduct usecase: $e");
      return false;
    }
  }

  Future<bool> updateProductAttributes({
    required int productId,
    required List<Map<String, dynamic>> attributes,
  }) async {
    try {
      final body = {
        "product_id": productId,
        "attributes": attributes,
      };

      final Response response = await ApiService().put(
        ApiUrls().apiUpdateProductAttributes(),
        body,
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        print("Update product attributes success");
        return true;
      } else {
        print("Update product attributes failed: ${data["message"]}");
        return false;
      }
    } catch (e) {
      print("Error at updateProductAttributes usecase: $e");
      return false;
    }
  }

  Future<bool> deleteProduct(int productId) async {
    try {
      final Response response = await ApiService().delete(
        ApiUrls().apiDeleteProduct(productId),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        print("Delete product success: ${data["message"]}");
        return true;
      } else {
        print("Delete product failed: ${data["message"]}");
        return false;
      }
    } catch (e) {
      print("Error at deleteProduct usecase: $e");
      return false;
    }
  }

  Future<bool> updateVariantsBulk({
    required int productId,
    required List<Map<String, dynamic>> variants,
  }) async {
    try {
      final body = {
        "product_id": productId,
        "variants": variants,
      };

      final Response response = await ApiService().put(
        ApiUrls().apiUpdateVariantsBulk(),
        body,
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        print("Update variants bulk success: ${data["message"]}");
        return true;
      } else {
        print("Update variants bulk failed: ${data["message"]}");
        return false;
      }
    } catch (e) {
      print("Error at updateVariantsBulk usecase: $e");
      return false;
    }
  }

  Future<List<Product>> getAllProductsPagination({
    int page = 1,
    int limit = AppNumber.limitLoad,
    String search = "",
    int? categoryId,
    String? priceSort,
    String? ratingSort,
    bool? isNewest,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetProductsPagination(
        page: page,
        limit: limit,
        search: search,
        categoryId: categoryId,
        priceSort: priceSort,
        ratingSort: ratingSort,
        isNewest: isNewest,
        minPrice: minPrice,
        maxPrice: maxPrice,
      ));
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        final List<dynamic> list = data["data"];
        return list.map((e) => Product.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at get all products with pagination usecase: $e");
      return [];
    }
  }

  Future<bool> updateCategory({
    required int id,
    String? name,
    bool? isActive,
  }) async {
    try {
      final Map<String, dynamic> bodyRequest = {};
      if (name != null) bodyRequest["name"] = name;
      if (isActive != null) bodyRequest["is_active"] = isActive;
      final Response response =
          await ApiService().put(ApiUrls().apiUpdateCategory(id), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"];
    } catch (e) {
      print("Error at updateCategory usecase: $e");
      rethrow;
    }
  }

  Future<bool> updateActiveProduct({
    required int id,
    required int isActive,
  }) async {
    try {
      final bodyRequest = {"is_active": isActive};
      final Response response = await ApiService().put(
        ApiUrls().apiUpdateProduct(id),
        bodyRequest,
      );
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"];
    } catch (e) {
      print("Error at updateActiveProduct usecase: $e");
      rethrow;
    }
  }

  Future<List<Category>> getSubCategories(int categoryId) async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetSubCategories(categoryId));
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        final List<dynamic> list = data["data"];
        return list.map((e) => Category.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at getSubCategories usecase: $e");
      rethrow;
    }
  }

  Future<List<ProductCompareResponse>> getAttributesOfProducts(
      List<int> productIds) async {
    try {
      final Map<String, dynamic> bodyRequest = {"product_ids": productIds};
      final Response response = await ApiService()
          .post(ApiUrls().apiGetAttributesOfProducts(), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      print("compare data: $data");
      if (data["success"] == true) {
        return List<ProductCompareResponse>.from(
          data["data"].map((e) => ProductCompareResponse.fromJson(e)),
        );
      } else {
        return [];
      }
    } catch (e) {
      print("Error at getAttributesOfProducts usecase: $e");
      Exception("Error at getAttributesOfProducts usecase: $e");
      rethrow;
    }
  }

  Future<List<Product>> getAllProductsByAdminRole({
    int page = 1,
    int limit = AppNumber.limitLoad,
    String search = "",
    int isActive = 1,
  }) async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetAllProductsByAdmin(
        page: page,
        limit: limit,
        search: search,
        isActive: isActive,
      ));
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        final List<dynamic> list = data["data"];
        return list.map((e) => Product.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at getAllProductsByAdminRole usecase: $e");
      Exception("Error at getAllProductsByAdminRole usecase: $e");
      rethrow;
    }
  }

  Future<ProductUpdateStatusResponse> updateStatusProduct(int productId, int status) async {
    try {
      final Map<String, dynamic> bodyRequest = {"is_active": status};
      final Response response = await ApiService()
          .patch(ApiUrls().apiUpdateActivityProduct(productId), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      return ProductUpdateStatusResponse.fromJson(data);
    } catch (e) {
      print("Error at updateStatusProduct usecase: $e");
      Exception("Error at updateStatusProduct usecase: $e");
      rethrow;
    }
  }

  Future<List<Category>> getAllCategoriesByAdminRole() async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetAllCategoriesByAdminRole());
      final Map<String, dynamic> responseData = json.decode(response.body);
      final List<dynamic> data = responseData['data'];

      if (data.isEmpty) {
        return [];
      } else {
        return data.map((e) => Category.fromJson(e)).toList();
      }
    } catch (e) {
      print("Error at get all categories usecase: $e");
      return [];
    }
  }
}
