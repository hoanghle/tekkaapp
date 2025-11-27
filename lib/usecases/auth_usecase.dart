import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/core/services/firebase_management.dart';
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
    final String fcmToken = await FirebaseManagementService().getCurrentFCMToken();
    final bodyRequest = {
      "email": email,
      "password": password,
      if (fcmToken != '') "fcm_token": fcmToken,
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
          statusCode: response.statusCode,
          status: data["success"],
          message: data["message"],
          accessToken: data["data"]["token"],
          user: User.fromJson(
            data["data"]["user"],
          ),
        );
      } else {
        return AuthResponse(
          statusCode: response.statusCode,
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

  Future<bool> sendForgetPasswordOTP(String email) async {
    try {
      final bodyRequest = {"email": email};
      final Response response = await ApiService()
          .patch(ApiUrls().apiSendForgetPasswordOTP(), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"];
    } catch (e) {
      print("Error at send forget password otp usecase: $e");
      return false;
    }
  }

  Future<bool> confirmForgetPasswordOTP({
    required String email,
    required String providedCode,
  }) async {
    try {
      final Map<String, dynamic> bodyRequest = {
        "email": email,
        "providedCode": providedCode,
      };
      final Response response = await ApiService()
          .post(ApiUrls().apiConfirmForgetPasswordOTP(), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"];
    } catch (e) {
      print("Error at confirm forget password otp usecase: $e");
      return false;
    }
  }

  Future<AuthResponse> resetPassword({
    required String email,
    required String confirmedPassword,
    required String newPassword,
  }) async {
    try {
      final Map<String, dynamic> bodyRequest = {
        "email": email,
        "newPassword": newPassword,
        "confirmedPassword": confirmedPassword,
      };
      final Response response =
          await ApiService().patch(ApiUrls().apiResetPassword(), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      return AuthResponse(
        statusCode: response.statusCode,
        status: data["success"],
        message: data["message"],
        user: null,
      );
    } catch (e) {
      print("Error at reset password usecase: $e");
      rethrow;
    }
  }

  Future<AuthResponse> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String rePassword,
  }) async {
    final Map<String, String> bodyRequest = {
      "username": fullName,
      "phoneNumber": phone,
      "email": email,
      "password": password,
      "confirmedPassword": rePassword,
    };
    try {
      final Response response = await ApiService().post(
        ApiUrls().apiRegister(),
        bodyRequest,
      );
      final Map<String, dynamic> data = json.decode(response.body);
      return AuthResponse(
        statusCode: response.statusCode,
        status: data["success"],
        message: data["message"],
        user: null,
      );
    } catch (e) {
      print("Error at register usecase: $e");
      rethrow;
    }
  }

  Future<bool> resendOTP(String email) async {
    final Response response = await ApiService()
        .post(ApiUrls().apiSendVerificationCode(), {"email": email.trim()});
    final Map<String, dynamic> data = json.decode(response.body);
    return data["success"];
  }

  Future<AuthResponse> verifyAccount(String email, String otp) async {
    try {
      final Response response = await ApiService().post(
          ApiUrls().apiVerifyAccount(),
          {"email": email.trim(), "providedCode": otp.trim()});
      final Map<String, dynamic> data = json.decode(response.body);
      print("Verify Account Response: $data");

      return AuthResponse(
        statusCode: response.statusCode,
        status: data["success"],
        message: data["message"] ?? "",
        user: null,
      );
    } catch (e) {
      print("Error at verify account usecase: $e");
      return AuthResponse(
        statusCode: 500,
        status: false,
        message: "Có lỗi xảy ra: $e",
        user: null,
      );
    }
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmedPassword,
  }) async {
    try {
      final bodyRequest = {
        "oldPassword": oldPassword,
        "newPassword": newPassword,
        "confirmedPassword": confirmedPassword
      };
      final Response response =
          await ApiService().patch(ApiUrls().apiChangePassword(), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"];
    } catch (e) {
      print("Error at change password usecase: $e");
      rethrow;
    }
  }
}
