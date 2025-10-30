import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';

class VoucherUsecase {
  static final VoucherUsecase _singleton = VoucherUsecase._internal();
  factory VoucherUsecase() => _singleton;
  VoucherUsecase._internal();

  Future<List<Voucher>> getUserAvailableVouchers() async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetUserAvailableVouchers());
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
}