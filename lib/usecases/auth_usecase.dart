import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/auth/auth_response.dart';
import 'package:tekka_flutter_project/models/user/user_model.dart';

class AuthUsecases {
  static final AuthUsecases _singleton = AuthUsecases._internal();
  factory AuthUsecases() => _singleton;
  AuthUsecases._internal();

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final bodyRequest = {
      "email": email,
      "password": password,
    };
    try {
      final Response response = await ApiService().post(
        ApiUrls().apiLogin(),
        bodyRequest,
      );
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        await SessionData.login(data["data"]["token"], data["data"]["user"]);
        return AuthResponse(
          status: data["success"],
          message: data["message"],
          user: User.fromJson(
            data["data"]["user"],
          ),
        );
      } else {
        print("error login: ${data["message"]}");
        return AuthResponse(
          status: data["success"],
          message: data["message"],
          user: null,
        );
      }
    } catch (e) {
      print("Error at login usecase: $e");
      rethrow;
    }
  }
}
