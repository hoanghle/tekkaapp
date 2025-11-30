import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/models/noti/notification.dart';
import 'package:tekka_flutter_project/models/noti/unread_noti_response.dart';

class NotiUsecases {
  static final _singleton = NotiUsecases._internal();
  factory NotiUsecases() => _singleton;
  NotiUsecases._internal();

  Future<List<Notification>> getOrderNotis() async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetNotifications(false));
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return (data["data"] as List)
            .map((e) => Notification.fromJson(e))
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at getOrderNotification usecase: $e");
      Exception("Error at getOrderNotification usecase: $e");
      rethrow;
    }
  }

  Future<List<Notification>> getSystemNotis() async {
    try {
      final Response response =
          await ApiService().get(ApiUrls().apiGetNotifications(true));
      final Map<String, dynamic> data = json.decode(response.body);
      print("Get system noti response data: $data");
      if (data["success"] == true) {
        return (data["data"] as List)
            .map((e) => Notification.fromJson(e))
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at getSystemNotis usecase: $e");
      Exception("Error at getSystemNotis usecase: $e");
      rethrow;
    }
  }

  Future<bool> readNotification(int notiId) async {
    try {
      final Response response = await ApiService().patch(
        ApiUrls().apiReadNotification(notiId),
        {},
      );
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"];
    } catch (e) {
      print("Error at readNotification usecase: $e");
      Exception("Error at readNotification usecase: $e");
      rethrow;
    }
  }

  Future<bool> readAllNotification({
    required bool isGlobal,
    required String fromDate,
    required String toDate,
  }) async {
    try {
      final Map<String, dynamic> bodyRequest = {
        "from_date": fromDate,
        "to_date": toDate
      };
      final Response response = await ApiService().patch(
        ApiUrls().apiReadAllNotifications(isGlobal),
        bodyRequest,
      );
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"];
    } catch (e) {
      print("Error at readAllNotification usecase: $e");
      Exception("Error at readAllNotification usecase: $e");
      rethrow;
    }
  }

  Future<UnreadNotiResponse?> getUnreadNotis() async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiCountUnreadNoti(),
      );
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return UnreadNotiResponse.fromJson(data);
      } else {
        return null;
      }
    } catch (e) {
      print("Error at getUnreadNotis usecase: $e");
      Exception("Error at getUnreadNotis usecase: $e");
      rethrow;
    }
  }

  Future<List<Notification>> getAdminSystemNotis({
    int limit = 20,
    int page = 1,
    String search = "",
    String fromDate = "",
    String toDate = "",
  }) async {
    try {
      final Response response = await ApiService().get(
        ApiUrls().apiGetAdminSystemNotifications(
          limit: limit,
          page: page,
          search: search,
          fromDate: fromDate,
          toDate: toDate,
        ),
      );
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return (data["data"] as List)
            .map((e) => Notification.fromJson(e))
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      print("Error at getAdminSystemNotis usecase: $e");
      Exception("Error at getAdminSystemNotis usecase: $e");
      rethrow;
    }
  }

  Future<Notification?> createSystemNotification({
    required String title,
    required String content,
    required bool isGlobal,
    NotificationData? notiData,
    List<int>? recipientIds,
  }) async {
    try {
      if (isGlobal == false && (recipientIds == null || recipientIds.isEmpty)) {
        throw Exception("Cần phải có danh sách người nhận!");
      }
      final Map<String, dynamic> bodyRequest = {
        "title": title,
        "body": content,
        "is_global": isGlobal,
        "data": notiData?.toJson() ?? {},
        "target_user_ids": recipientIds ?? [],
      };
      final Response response = await ApiService().post(
        ApiUrls().apiCreateNotification(),
        bodyRequest,
      );
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return Notification.fromJson(data["data"]);
      } else {
        return null;
      }
    } catch (e) {
      print("Error at createSystemNotification usecase: $e");
      Exception("Error at createSystemNotification usecase: $e");
      rethrow;
    }
  }

  Future<bool> updateNotificationStatus({
    required int notiId,
    required bool isActive,
  }) async {
    try {
      final Map<String, dynamic> bodyRequest = {
        "is_active": isActive,
      };
      final Response response = await ApiService().patch(
        ApiUrls().apiUpdateNotification(notiId),
        bodyRequest,
      );
      final Map<String, dynamic> data = json.decode(response.body);
      print("Update noti status response data: $data");
      return data["success"];
    } catch (e) {
      print("Error at updateNotificationStatus usecase: $e");
      Exception("Error at updateNotificationStatus usecase: $e");
      rethrow;
    }
  }
}
