import 'package:tekka_flutter_project/core/configs/api/my_enviroment.dart';

class ApiUrls {
  static final ApiUrls _singleton = ApiUrls._internal();
  factory ApiUrls() => _singleton;
  ApiUrls._internal();

  static final String baseUrl = Enviroment.baseUrl;

  // authentication
  Uri apiLogin() => Uri.parse('$baseUrl/api/auth/login');
  Uri apiSendForgetPasswordOTP() => Uri.parse('$baseUrl/api/auth/send-forgot-password-code');
  Uri apiConfirmForgetPasswordOTP() => Uri.parse('$baseUrl/api/auth/confirm-forgot-verification-code');
  Uri apiResetPassword() => Uri.parse('$baseUrl/api/auth/reset-password');
  Uri apiSendVerificationCode() => Uri.parse('$baseUrl/api/auth/send-verification-code');
  Uri apiRegister() => Uri.parse('$baseUrl/api/auth/register');
  Uri apiVerifyAccount() => Uri.parse('$baseUrl/api/auth/confirmed-verification-code');

  //category
  Uri apiGetAllCategories() => Uri.parse("$baseUrl/api/category/get-all-categories");
  Uri apiCreateCategory() => Uri.parse("$baseUrl/api/category/create-category");
  Uri apiDeleteCategory(int id) => Uri.parse("$baseUrl/api/category/delete-category/$id");
  Uri apiGetAllAttributes() => Uri.parse("$baseUrl/api/attribute/get-all-attributes");
  Uri apiAddAttributeToCategory() => Uri.parse("$baseUrl/api/category-attributes/bulk");
  // user
  Uri apiGetProfileByToken() => Uri.parse('$baseUrl/api/user/get-profile-by-token');
}