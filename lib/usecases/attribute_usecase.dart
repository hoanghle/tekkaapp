import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/models/attribute/attribute_model.dart';

class AttributeUsecase {
  static final AttributeUsecase _singleton = AttributeUsecase._internal();
  factory AttributeUsecase() => _singleton;
  AttributeUsecase._internal();

  Future<Attribute?> createAttribute(String name) async {
    try {
      final Response response = await ApiService()
          .post(ApiUrls().apiCreateAttribute(), {"name": name});
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return Attribute.fromJson(data["data"]);
      } else {
        return null;
      }
    } catch (e) {
      print("Error at create attribute usecase: $e");
      rethrow;
    }
  }

  Future<Attribute?> updateAttribute(int id, {String? name, int? isActive}) async {
    try {
      Map<String, dynamic> bodyRequest = {};
      if (name != null) bodyRequest["name"] = name;
      if (isActive != null) bodyRequest["is_active"] = isActive;
      final Response response = await ApiService().put(ApiUrls().apiUpdateAttribute(id), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return Attribute.fromJson(data["data"]);
      } else {
        return null;
      }
    } catch (e) {
      print("Error at update attribute usecase: $e");
      rethrow;
    }
  }
}
