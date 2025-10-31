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
  Uri apiChangePassword() => Uri.parse('$baseUrl/api/auth/change-password');

  // user
  Uri apiGetProfileByToken() => Uri.parse('$baseUrl/api/user/get-profile-by-token');
  Uri apiUpdateUserProfileById(int userId) => Uri.parse('$baseUrl/api/user/update-profile-by-id/$userId');
  Uri apiGetAllUsers() => Uri.parse('$baseUrl/api/user/get-all-users');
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
  Uri apiGetUserAvailableVouchers() => Uri.parse("$baseUrl/api/voucher/get-available-vouchers-for-user");
  Uri apiGetAllVouchers() => Uri.parse("$baseUrl/api/voucher/get-all-vouchers");
  Uri apiApplyVoucherByCode() => Uri.parse("$baseUrl/api/voucher/apply-voucher");
  Uri apiAddVoucherByCode() => Uri.parse("$baseUrl/api/voucher/add-voucher");
  Uri apiCreateVoucher() => Uri.parse("$baseUrl/api/voucher/create-voucher");
  Uri apiUpdateVoucher(int voucherId) => Uri.parse("$baseUrl/api/voucher/update-voucher/$voucherId");
  Uri apiDeleteVoucher(int voucherId) => Uri.parse("$baseUrl/api/voucher/delete-voucher/$voucherId");
}