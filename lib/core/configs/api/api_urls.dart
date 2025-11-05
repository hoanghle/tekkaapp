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
  Uri apiCreateCategory() => Uri.parse("$baseUrl/api/category/create-category");
  Uri apiGetAllCategories() => Uri.parse("$baseUrl/api/category/get-all-categories");
  Uri apiDeleteCategory(int id) => Uri.parse("$baseUrl/api/category/delete-category/$id");
  Uri apiGetAllAttributes() => Uri.parse("$baseUrl/api/attribute/get-all-attributes");
  Uri apiAddAttributeToCategory() => Uri.parse("$baseUrl/api/category-attributes/bulk");
  Uri apiGetAttributesByCategory(int categoryId) => Uri.parse("$baseUrl/api/category-attributes/$categoryId");
  Uri apiUploadImage() => Uri.parse("$baseUrl/api/upload/upload-image/");
  //product
  Uri apiGetAllProducts() => Uri.parse("$baseUrl/api/product/get-all-products");
  Uri apiGetProductById(int productId) => Uri.parse("$baseUrl/api/product/$productId");
  Uri apiCreateProduct() => Uri.parse("$baseUrl/api/product/create-product");
  Uri apiUpdateProduct(int productId) => Uri.parse("$baseUrl/api/product/$productId");
  Uri apiDeleteProduct(int productId) => Uri.parse("$baseUrl/api/product/$productId");
  Uri apiGetProductsByCategory(int categoryId) => Uri.parse("$baseUrl/api/product/category/$categoryId");
  Uri apiSearchProducts(String query, int categoryId) => Uri.parse("$baseUrl/api/product/search?query=$query&categoryId=$categoryId");
  Uri apiAddAttributesToProduct() => Uri.parse("$baseUrl/api/product-attributes/bulk");
  Uri apiUpdateProductAttributes() => Uri.parse("$baseUrl/api/product-attributes/bulk-update");
  Uri apiCreateVariant() => Uri.parse("$baseUrl/api/product-variants/");
  Uri apiCreateVariantsBulk() => Uri.parse("$baseUrl/api/product-variants/bulk");
  Uri apiUpdateVariantsBulk() => Uri.parse("$baseUrl/api/product-variants/bulk-update");
  //comment
  Uri apiGetComments(int productId, {int page = 1, int limit = 5}) =>
      Uri.parse("$baseUrl/api/comments?product_id=$productId&page=$page&limit=$limit");
  Uri apiCreateComment() => Uri.parse("$baseUrl/api/comments");
  Uri apiDeleteComment(int commentId) => Uri.parse("$baseUrl/api/comments/$commentId");
  // user
  Uri apiGetProfileByToken() => Uri.parse('$baseUrl/api/user/get-profile-by-token');
}