import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';

class VoucherUsecase {
  static final VoucherUsecase _singleton = VoucherUsecase._internal();
  factory VoucherUsecase() => _singleton;
  VoucherUsecase._internal();

  Future<List<Voucher>> getUserAvailableVouchers(List<int> productIds) async {
    try {
      final Map<String, dynamic> bodyRequest = {"product_ids": productIds};
      print("bodyRequest: $bodyRequest");
      final Response response =
          await ApiService().post(ApiUrls().apiGetVouchersForOrder(), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      print("data: $data");
      if (data["success"] == true) {
        final List<Voucher> vouchers = (data["data"] as List)
            .map((voucherJson) => Voucher.fromJson(voucherJson))
            .toList();
        return vouchers;
      } else {
        return [];
      }
    } catch (e) {
      print("Error at get user available vouchers usecase: $e");
      return [];
    }
  }

  Future<Map<String, dynamic>> applyVoucherByCode(String code) async {
    try {
      final Response response = await ApiService().post(
        ApiUrls().apiAddVoucherByCode(),
        {"code": code},
      );
      final Map<String, dynamic> data = json.decode(response.body);
      final res = {
        "success": data["success"] ?? false,
        "message": data["message"] ?? "Có lỗi xảy ra",
      };
      print("result of apply voucher by code usecase: $res");
      return res;
    } catch (e) {
      print("Error at apply voucher by code usecase: $e");
      rethrow;
    }
  }

  Future<List<Voucher>> getAllVouchers() async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetAllVouchers());
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        final List<Voucher> vouchers = (data["data"] as List)
            .map((voucherJson) => Voucher.fromJson(voucherJson))
            .toList();
        return vouchers;
      } else {
        return [];
      }
    } catch (e) {
      print("Error at get all vouchers usecase: $e");
      return [];
    }
  }

  Future<Voucher?> createVoucher({
    required String code,
    required String name,
    required int value,
    required String description,
    required DateTime timeStart,
    required DateTime timeEnd,
    required String type,
    required int minOrderValue,
    required int totalQuantity,
    required int userLimtValue,
    required String applyScope,
    required bool isActive,
    required bool isRequired,
    int? maxDiscountValue,
    List<int>? categoryIds,
    List<int>? productIds,
  }) async {
    try {
      final Map<String, dynamic> bodyRequest = {
        "code": code,
        "name": name,
        "value": value,
        "description": description,
        "time_start": timeStart.toIso8601String(),
        "time_end": timeEnd.toIso8601String(),
        "types": type,
        "min_order_value": minOrderValue,
        "max_discount": maxDiscountValue,
        "usage_limit": totalQuantity,
        "user_limit": userLimtValue,
        "apply_scope": applyScope,
        "is_active": isActive == true ? 1 : 0,
        "is_required_code": isRequired == true ? 1 : 0,
        "product_ids": productIds ?? [],
      };
      print("body request: $bodyRequest");
      final Response response =
          await ApiService().post(ApiUrls().apiCreateVoucher(), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      print("data: $data");
      if (data["success"] == true) {
        final Voucher voucher = Voucher.fromJson(data["data"]);
        return voucher;
      } else {
        return null;
      }
    } catch (e) {
      print("Error at create voucher usecase: $e");
      rethrow;
    }
  }

  Future<Voucher?> updateVoucher({
    required int id,
    required String code,
    required String name,
    required int value,
    required String description,
    required DateTime timeStart,
    required DateTime timeEnd,
    required String type,
    required int minOrderValue,
    required int totalQuantity,
    required int userLimtValue,
    required String applyScope,
    required bool isActive,
    required bool isRequired,
    int? maxDiscountValue,
    List<int>? categoryIds,
    List<int>? productIds,
  }) async {
    try {
      final Map<String, dynamic> bodyRequest = {
        "code": code,
        "name": name,
        "value": value,
        "description": description,
        "time_start": timeStart.toIso8601String(),
        "time_end": timeEnd.toIso8601String(),
        "types": type,
        "min_order_value": minOrderValue,
        "max_discount": maxDiscountValue,
        "usage_limit": totalQuantity,
        "user_limit": userLimtValue,
        "apply_scope": applyScope,
        "is_active": isActive == true ? 1 : 0,
        "is_required_code": isRequired == true ? 1 : 0,
        "product_ids": productIds ?? [],
      };
      final Response response =
          await ApiService().put(ApiUrls().apiUpdateVoucher(id), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        final Voucher voucher = Voucher.fromJson(data["data"]);
        return voucher;
      } else {
        return null;
      }
    } catch (e) {
      print("Error at update voucher usecase: $e");
      rethrow;
    }
  }

  Future<int> deleteVoucher(int id) async {
    try {
      final Response response =
          await ApiService().delete(ApiUrls().apiDeleteVoucher(id));
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return id;
      } else {
        return 0;
      }
    } catch (e) {
      print("Error at delete voucher usecase: $e");
      rethrow;
    }
  }

  Future<List<Voucher>> getAvailableVouchers() async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetAvailableVouchers());
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return (data["data"] as List).map((e) => Voucher.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at get available vouchers usecase: $e");
      rethrow;
    }
  }

  Future<List<Voucher>> getDisabledVouchers() async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetDisabledVouchers());
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return (data["data"] as List).map((e) => Voucher.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at get disabled vouchers usecase: $e");
      rethrow;
    }
  }

  Future<Voucher?> updateVoucherStatus(
    int voucherId,
    int isActive,
  ) async {
    try {
      final Map<String, dynamic> bodyRequest = {"is_active": isActive};
      final Response response = await ApiService()
          .patch(ApiUrls().apiUpdateStatusVoucher(voucherId), bodyRequest);
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        final Voucher voucher = Voucher.fromJson(data["data"]);
        return voucher;
      } else {
        return null;
      }
    } catch (e) {
      print("Error at update voucher status usecase: $e");
      rethrow;
    }
  }
}
