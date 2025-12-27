import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:tekka_flutter_project/core/configs/api/my_enviroment.dart';
import 'package:tekka_flutter_project/core/constants/numbers.dart';

class ApiUrls {
  static final ApiUrls _singleton = ApiUrls._internal();
  factory ApiUrls() => _singleton;
  ApiUrls._internal();

  static final String baseUrl = Enviroment.baseUrl;
  static final String n8nBaseUrl = dotenv.env['N8N_BASE_URL'] ?? '';

  // authentication
  Uri apiLogin() => Uri.parse('$baseUrl/api/auth/login');
  Uri apiSendForgetPasswordOTP() => Uri.parse('$baseUrl/api/auth/send-forgot-password-code');
  Uri apiConfirmForgetPasswordOTP() => Uri.parse('$baseUrl/api/auth/confirm-forgot-verification-code');
  Uri apiResetPassword() => Uri.parse('$baseUrl/api/auth/reset-password');
  Uri apiSendVerificationCode() => Uri.parse('$baseUrl/api/auth/send-verification-code');
  Uri apiRegister() => Uri.parse('$baseUrl/api/auth/register');
  Uri apiVerifyAccount() => Uri.parse('$baseUrl/api/auth/confirmed-verification-code');
  Uri apiChangePassword() => Uri.parse('$baseUrl/api/auth/change-password');

  //category
  Uri apiCreateCategory() => Uri.parse("$baseUrl/api/category/create-category");
  Uri apiCreateFullCategory() => Uri.parse("$baseUrl/api/category/create-full-category");
  Uri apiGetAllCategories() => Uri.parse("$baseUrl/api/category/get-all-categories");
  Uri apiGetAllCategoriesByAdminRole() => Uri.parse("$baseUrl/api/category/get-admin-all-categories");
  Uri apiDeleteCategory(int id) => Uri.parse("$baseUrl/api/category/delete-category/$id");
  Uri apiGetAllAttributes({
    String search = "",
  }) => Uri.parse("$baseUrl/api/attribute/get-all-attributes?search=$search");
  Uri apiAddAttributeToCategory() => Uri.parse("$baseUrl/api/category-attributes/bulk");
  Uri apiGetAttributesByCategory(int categoryId) => Uri.parse("$baseUrl/api/category-attributes/$categoryId");
  Uri apiUploadImage() => Uri.parse("$baseUrl/api/upload/upload-image/");
  Uri apiUpdateCategory(int id) => Uri.parse("$baseUrl/api/category/update-category/$id");
  Uri apiGetSubCategories(int id) => Uri.parse("$baseUrl/api/category/get-sub-categories/$id");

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
  Uri apiUpdateActivityProduct(int productId) => Uri.parse("$baseUrl/api/product/$productId/status");
  Uri apiGetProductsPagination({
    int limit = AppNumber.limitLoad, 
    int page = 1, 
    String search = "",
    int? categoryId,
    String? priceSort,
    String? ratingSort,
    bool? isNewest,
    double? minPrice,
    double? maxPrice,
  }) {
    final queryParams = {
      'limit': limit.toString(),
      'page': page.toString(),
      if (search.isNotEmpty) 'search': search,
      if (categoryId != null) 'categoryId': categoryId.toString(),
      if (priceSort != null) 'priceSort': priceSort,
      if (ratingSort != null) 'ratingSort': ratingSort,
      if (isNewest != null) 'isNewest': isNewest.toString(),
      if (minPrice != null) 'minPrice': minPrice.toString(),
      if (maxPrice != null) 'maxPrice': maxPrice.toString(),
    };
    
    final uri = Uri.parse("$baseUrl/api/product/get-all-products-with-pagination");
    return uri.replace(queryParameters: queryParams);
  }
  Uri apiGetAttributesOfProducts() => Uri.parse("$baseUrl/api/product/get-attribute-of-products");
  Uri apiGetAllProductsByAdmin({
    int limit = AppNumber.limitLoad,
    int page = 1,
    int isActive = 1,
    String search = "",
  }) => Uri.parse("$baseUrl/api/product/get-all-products-by-admin?limit=$limit&page=$page&is_active=$isActive&search=$search");

  // attribute
  Uri apiCreateAttribute() => Uri.parse("$baseUrl/api/attribute/create-attribute");
  Uri apiUpdateAttribute(int id) => Uri.parse("$baseUrl/api/attribute/update-attribute/$id");

  //comment
  Uri apiGetComments(int productId) => Uri.parse("$baseUrl/api/comment/$productId");
  Uri apiCreateComment(int productId) => Uri.parse("$baseUrl/api/comment/$productId");
  Uri apiDeleteComment(int commentId) => Uri.parse("$baseUrl/api/comment/$commentId/delete");

  //product review
  Uri apiGetReviewsByProduct(int productId) => Uri.parse("$baseUrl/api/review/product/$productId");
  Uri apiGetReviewStars(int productId) => Uri.parse("$baseUrl/api/review/product/$productId/stars");
  Uri apiCheckReviewed({required int orderId, required int productId}) => Uri.parse("$baseUrl/api/review/check?orderId=$orderId&productId=$productId");
  Uri apiCreateReview(int productId) => Uri.parse("$baseUrl/api/review/product/$productId");
  Uri apiToggleLikeReview(int reviewId) => Uri.parse("$baseUrl/api/review/$reviewId/like");
  Uri apiDeleteReview(int reviewId) => Uri.parse("$baseUrl/api/review/$reviewId/delete");
  Uri apiAdminHideReview(int reviewId) => Uri.parse("$baseUrl/api/review/$reviewId/admin-delete");

  //cart
  Uri apiAddToCart() => Uri.parse("$baseUrl/api/cart/add-to-cart");
  Uri apiGetCart(int userId) => Uri.parse("$baseUrl/api/cart/$userId");
  Uri apiUpdateQuantity() => Uri.parse("$baseUrl/api/cart/update-quantity");
  Uri apiDeleteCartItem(int itemId) => Uri.parse("$baseUrl/api/cart/remove-item/$itemId");

  //order
  Uri apiCreateOrder() => Uri.parse("$baseUrl/api/order/create");
  Uri apiGetOrdersByUser(int userId) => Uri.parse("$baseUrl/api/order/user/$userId");
  Uri apiGetOrderById(int orderId) => Uri.parse("$baseUrl/api/order/$orderId");
  Uri apiGetAllOrders() => Uri.parse("$baseUrl/api/order/get-all-orders");
  Uri apiUpdateOrderStatus(int orderId) => Uri.parse("$baseUrl/api/order/$orderId/status");
  Uri apiCancelOrder(int orderId) => Uri.parse("$baseUrl/api/order/$orderId/cancel");
  Uri apiUserConfirmReceived(int orderId) => Uri.parse("$baseUrl/api/order/$orderId/confirm");
  Uri apiAdminUpdateOrderStatus(int orderId) => Uri.parse("$baseUrl/api/order/admin/orders/$orderId/status");
  Uri apiCreateVnpPaymentLink() => Uri.parse("$baseUrl/api/payment/create-payment");
  Uri apiUpdateTransaction() => Uri.parse("$baseUrl/api/payment/update-transaction");
  
  //home
  Uri apiGetHomeProducts() => Uri.parse("$baseUrl/api/home/get-products");
  Uri apiGetHomeBanners() => Uri.parse("$baseUrl/api/home/get-banner");
  
  //banner management
  Uri apiGetAllBanners() => Uri.parse("$baseUrl/api/banner/list");
  Uri apiCreateBanner() => Uri.parse("$baseUrl/api/banner/create");
  Uri apiUpdateBanner(int id) => Uri.parse("$baseUrl/api/banner/$id");
  Uri apiDeleteBanner(int id) => Uri.parse("$baseUrl/api/banner/$id");
  Uri apiToggleBannerActive(int id) => Uri.parse("$baseUrl/api/banner/$id/toggle-active");
  Uri apiReorderBanners() => Uri.parse("$baseUrl/api/banner/reorder/update");

  // user
  Uri apiGetProfileByToken() => Uri.parse('$baseUrl/api/user/get-profile-by-token');
  Uri apiUpdateUserProfileById(int userId) => Uri.parse('$baseUrl/api/user/update-profile-by-id/$userId');
  Uri apiGetAllUsers({String? search}) => Uri.parse('$baseUrl/api/user/get-all-users?search=$search');
  Uri apiActivateUser(int userId) => Uri.parse('$baseUrl/api/user/activate-user/$userId');
  Uri apiUnactivateUser(int userId) => Uri.parse('$baseUrl/api/user/unactivate-user/$userId');
  Uri apiChangeRoleUser(int userId) => Uri.parse('$baseUrl/api/user/change-role/$userId');

  // address
  Uri apiGetProvinces() => Uri.parse("$baseUrl/api/location/get-provinces");
  Uri apiGetDistricts(String provinceCode) => Uri.parse("$baseUrl/api/location/get-districts?provinceCode=$provinceCode");
  Uri apiGetWards(String districtCode) => Uri.parse("$baseUrl/api/location/get-wards?districtCode=$districtCode");
  Uri apiGetAddressesByUserId(int userId) => Uri.parse("$baseUrl/api/user/get-all-addresses/$userId");
  Uri apiCreateAddress(int userId) => Uri.parse("$baseUrl/api/user/create-new-address/$userId");
  Uri apiUpdateAddress(int addressId) => Uri.parse("$baseUrl/api/user/update-address/$addressId");
  Uri apiDeleteAddress(int addressId) => Uri.parse("$baseUrl/api/user/delete-address/$addressId");

  // voucher
  Uri apiGetVouchersForOrder() => Uri.parse("$baseUrl/api/voucher/get-available-vouchers-for-order");
  Uri apiGetAllVouchers() => Uri.parse("$baseUrl/api/voucher/get-all-vouchers");
  Uri apiApplyVoucherByCode() => Uri.parse("$baseUrl/api/voucher/apply-voucher");
  Uri apiAddVoucherByCode() => Uri.parse("$baseUrl/api/voucher/add-voucher");
  Uri apiCreateVoucher() => Uri.parse("$baseUrl/api/voucher/create-voucher");
  Uri apiUpdateVoucher(int voucherId) => Uri.parse("$baseUrl/api/voucher/update-voucher/$voucherId");
  Uri apiDeleteVoucher(int voucherId) => Uri.parse("$baseUrl/api/voucher/delete-voucher/$voucherId");
  Uri apiGetProductsInVoucher(int voucherId) => Uri.parse("$baseUrl/api/voucher/get-products-in-voucher/$voucherId");
  Uri apiGetAvailableVouchers() => Uri.parse("$baseUrl/api/voucher/get-available-vouchers");
  Uri apiGetDisabledVouchers() => Uri.parse("$baseUrl/api/voucher/get-disabled-vouchers");
  Uri apiUpdateStatusVoucher(int voucherId) => Uri.parse("$baseUrl/api/voucher/update-voucher-status/$voucherId");

  // AI
  Uri apiAIChat() => Uri.parse("$n8nBaseUrl/ai-agent/chatbot");
  Uri apiGetChatBotHistory({required int sessionId, int page = 1, int limit = AppNumber.limitLoad}) 
  => Uri.parse("$n8nBaseUrl/ai-agent/get-chat-histories?page=$page&limit=$limit&session_id=$sessionId");
  Uri apiAICompare() => Uri.parse("$n8nBaseUrl/ai-agent/ai-compare");

  // fcm
  Uri apiCreateFCMToken() => Uri.parse("$baseUrl/api/fcm-token/create-fcm-token");
  Uri apiDeleteFCMToken() => Uri.parse("$baseUrl/api/fcm-token/delete-fcm-token");

  // notification
  Uri apiGetNotifications(bool isSystem) =>  Uri.parse("$baseUrl/api/notification/get-notifications?is_system=$isSystem");
  Uri apiCreateNotification() => Uri.parse("$baseUrl/api/notification/create-notification");
  Uri apiReadNotification(int notiId) => Uri.parse("$baseUrl/api/notification/read-noti/$notiId");
  Uri apiReadAllNotifications(bool isGlobal) => Uri.parse("$baseUrl/api/notification/read-all-noti?is_system=$isGlobal");
  Uri apiCountUnreadNoti() => Uri.parse("$baseUrl/api/notification/count-unread-summary");
  Uri apiGetAdminSystemNotifications({
    int limit = AppNumber.limitLoad,
    int page = 1,
    String search = "",
    String fromDate = "",
    String toDate = "",
  }) 
    => Uri.parse("$baseUrl/api/notification/get-system-notifications?page=$page&limit=$limit&search=$search&start_date=$fromDate&end_date=$toDate");

  Uri apiUpdateNotification(int notiId) => Uri.parse("$baseUrl/api/notification/update-notification/$notiId");

  // favorite
  Uri apiAddToFavorites() => Uri.parse("$baseUrl/api/favorite");
  Uri apiRemoveFromFavorites(int productId) => Uri.parse("$baseUrl/api/favorite/$productId");
  Uri apiGetUserFavorites() => Uri.parse("$baseUrl/api/favorite");

  // statistics
  Uri apiGetRevenueByYear(int year) => Uri.parse("$baseUrl/api/statistics/revenue/$year");
  Uri apiGetInventoryByCategory(int categoryId) => Uri.parse("$baseUrl/api/statistics/inventory/$categoryId");
  Uri apiGetTopProducts({int limit = 5}) => Uri.parse("$baseUrl/api/statistics/top-products?limit=$limit");
  Uri apiGetOrderStatusStats({String range = "all"}) => Uri.parse("$baseUrl/api/statistics/orders/status?range=$range");
  Uri apiGetMonthlyProductStats({int? year, int? month}) {
    final queryParams = <String, String>{};
    if (year != null) queryParams['year'] = year.toString();
    if (month != null) queryParams['month'] = month.toString();
    
    final uri = Uri.parse("$baseUrl/api/statistics/products/monthly");
    return queryParams.isEmpty ? uri : uri.replace(queryParameters: queryParams);
  }

  // search suggestions
  Uri apiGetSearchSuggestions({String query = "", int limit = 10}) {
    final queryParams = {
      if (query.isNotEmpty) 'query': query,
      'limit': limit.toString(),
    };
    final uri = Uri.parse("$baseUrl/api/search-suggestion/suggestions");
    return uri.replace(queryParameters: queryParams);
  }
  Uri apiGetUserSearchHistory({int limit = 10}) => Uri.parse("$baseUrl/api/search-suggestion/history?limit=$limit");
  Uri apiClearUserSearchHistory() => Uri.parse("$baseUrl/api/search-suggestion/history");
  Uri apiGetTrendingSearches({int limit = 10, int days = 7}) => Uri.parse("$baseUrl/api/search-suggestion/trending?limit=$limit&days=$days");
}