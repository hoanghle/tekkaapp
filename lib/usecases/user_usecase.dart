import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/address/district_model.dart';
import 'package:tekka_flutter_project/models/address/province_model.dart';
import 'package:tekka_flutter_project/models/address/user_address_model.dart';
import 'package:tekka_flutter_project/models/address/ward_model.dart';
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
      if (userName != null && userName.isNotEmpty)
        bodyRequest["username"] = userName;
      if (phoneNumber != null && phoneNumber.isNotEmpty)
        bodyRequest["phoneNumber"] = phoneNumber;
      if (gender != null) bodyRequest["gender"] = gender;
      print("body request: $bodyRequest");
      final Response response = await ApiService()
          .put(ApiUrls().apiUpdateUserProfileById(userId), bodyRequest);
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

  Future<List<User>> getUserList({String? search}) async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetAllUsers(search: search ?? ""));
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
      final Response response =
          await ApiService().patch(ApiUrls().apiActivateUser(id), {});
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
      final Response response =
          await ApiService().patch(ApiUrls().apiUnactivateUser(id), {});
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
      final Response response = await ApiService()
          .patch(ApiUrls().apiChangeRoleUser(id), bodyRequest);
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

  Future<List<Province>> getAllProvinces() async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetProvinces());
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return (data["data"] as List).map((e) => Province.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at get all provinces usecase: $e");
      rethrow;
    }
  }

  Future<List<District>> getAllDistrict(String provinceCode) async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetDistricts(provinceCode));
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return (data["data"] as List).map((e) => District.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at get all district usecase: $e");
      rethrow;
    }
  }

  Future<List<Ward>> getAllWards(String districtCode) async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetWards(districtCode));
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return (data["data"] as List).map((e) => Ward.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at get all wards usecase: $e");
      rethrow;
    }
  }

  Future<List<UserAddress>> getUserAddress(int userId) async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetAddressesByUserId(userId));
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return (data["data"] as List)
            .map((e) => UserAddress.fromJson(e))
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at get user address usecase: $e");
      rethrow;
    }
  }

  Future<bool> createNewAddress({
    required int userId,
    required String receiverName,
    required String receiverPhone,
    required String receiverAddressDetailed,
    required String provinceCode,
    required String provinceName,
    required String districtCode,
    required String districtName,
    required String wardCode, 
    required String wardName,
    required int isDefault,
  }) async {
    try {
      final Map<String, dynamic> bodyRequest = {
        "receiverName": receiverName,
        "receiverPhone": receiverPhone,
        "receiverAddressDetailed": receiverAddressDetailed,
        "provinceCode": provinceCode,
        "provinceName": provinceName,
        "districtCode": districtCode,
        "districtName": districtName,
        "wardCode": wardCode,
        "wardName": wardName,
        "isDefault": isDefault
      };
      final Response response = await ApiService().post(ApiUrls().apiCreateAddress(userId), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"];
    } catch (e) {
      print("Error at create new address usecase: $e");
      rethrow;
    }
  }

  Future<UserAddress?> updateAddress(int addressId, {
    String? receiverName,
    String? receiverPhone,
    String? receiverAddressDetailed,
    String? provinceCode,
    String? provinceName,
    String? districtCode,
    String? districtName,
    String? wardCode, 
    String? wardName,
    int? isDefault,
  }) async {
    try {
      final Map<String, dynamic> bodyRequest = {};
      if (receiverName != null) bodyRequest["receiverName"] = receiverName;
      if (receiverPhone != null) bodyRequest["receiverPhone"] = receiverPhone;
      if (receiverAddressDetailed != null) bodyRequest["receiverAddressDetailed"] = receiverAddressDetailed;
      if (provinceCode != null) bodyRequest["provinceCode"] = provinceCode;
      if (provinceName != null) bodyRequest["provinceName"] = provinceName;
      if (districtCode != null) bodyRequest["districtCode"] = districtCode;
      if (districtName != null) bodyRequest["districtName"] = districtName;
      if (wardCode != null) bodyRequest["wardCode"] = wardCode;
      if (wardName != null) bodyRequest["wardName"] = wardName;
      if (isDefault != null) bodyRequest["isDefault"] = isDefault;
      final Response response = await ApiService().patch(ApiUrls().apiUpdateAddress(addressId), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return UserAddress.fromJson(data["data"]);
      } else {
        return null;
      }
    } catch (e) {
      print("Error at update address usecase: $e");
      rethrow;
    }
  }

  Future<bool> deleteAddress(int addressId) async {
    try {
      final Response response = await ApiService().delete(ApiUrls().apiDeleteAddress(addressId));
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"];
    } catch (e) {
      print("Error at delete address usecase: $e");
      rethrow;
    }
  }
}
