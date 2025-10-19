import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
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

  Future<bool> updateUserProfile({
    required int userId,
    String? userName,
    String? phoneNumber,
    int? gender,
  }) async {
    try {
      final Map<String, dynamic> bodyRequest = {};
      if (userName != null && userName.isNotEmpty) bodyRequest["username"] = userName;
      if (phoneNumber != null && phoneNumber.isNotEmpty) bodyRequest["phoneNumber"] = phoneNumber;
      if (gender != null) bodyRequest["gender"] = gender;
      print("body request: $bodyRequest");
      final Response response = await ApiService().put(ApiUrls().apiUpdateUserProfileById(userId), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        final String token = await SessionData.token();
        print("data user: ${data["data"]}");
        print("token : $token");
        await SessionData.login(token, data["data"]);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Error at update user profile usecase: $e");
      rethrow;
    }
  }

  Future<List<User>> getUserList() async {
    try {
      final Response response = await ApiService().get(ApiUrls().apiGetAllUsers());
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return (data["data"] as List).map((e) => User.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at get user list usecase: $e");
      rethrow;
    }
  }

  Future<User?> activateUser(int id) async {
    try {
      final Response response = await ApiService().patch(ApiUrls().apiActivateUser(id), {});
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return User.fromJson(data["data"]);
      } else {
        return null;
      }
    } catch (e) {
      print("Error at activate user usecase: $e");
      rethrow;
    }
  }

  Future<User?> unactivateUser(int id) async {
    try {
      final Response response = await ApiService().patch(ApiUrls().apiUnactivateUser(id), {});
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return User.fromJson(data["data"]);
      } else {
        return null;
      }
    } catch (e) {
      print("Error at unactivate user usecase: $e");
      rethrow;
    }
  }

  Future<User?> changeRole(int id, int roleId) async {
    try {
      final bodyRequest = {"roleId": roleId};
      final Response response = await ApiService().patch(ApiUrls().apiChangeRoleUser(id), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return User.fromJson(data["data"]);
      } else {
        return null;
      }
    } catch (e) {
      print("Error at change role usecase: $e");
      rethrow;
    }
  }
}
