import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/models/user/user_model.dart';

class UserUsecases {
  static final UserUsecases _singleton = UserUsecases._internal();
  factory UserUsecases() => _singleton;
  UserUsecases._internal();

  Future<User?> getProfileByToken(String token) async {
    try {
      ApiService.authorizeHeader(token);
      final Response response =
          await ApiService().get(ApiUrls().apiGetProfileByToken());
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == false) {
        return null;
      } else {
        return User.fromJson(data["data"]);
      }
    } catch (e) {
      print("Error at get profile by token usecase: $e");
      rethrow;
    }
  }
}
