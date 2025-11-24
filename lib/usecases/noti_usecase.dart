import 'dart:convert';

import 'package:http/http.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/models/noti/notification.dart';

class NotiUsecases {
  static final _singleton = NotiUsecases._internal();
  factory NotiUsecases() => _singleton;
  NotiUsecases._internal();

  Future<List<Notification>> getOrderNotis() async {
    try {
      final Response response = await ApiService().get(
          ApiUrls().apiGetNotifications(false)
      );
      final Map<String, dynamic> data = json.decode(response.body);
      print("data: $data");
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
      final Response response = await ApiService().get(
          ApiUrls().apiGetNotifications(true)
      );
      final Map<String, dynamic> data = json.decode(response.body);
      if (data["success"] == true) {
        return (data["notifications"] as List)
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

  Future<bool> readAllNotification() async {
    try {
      final Response response = await ApiService().patch(
          ApiUrls().apiReadAllNotifications(),
          {},
      );
      final Map<String, dynamic> data = json.decode(response.body);
      return data["success"];
    } catch (e) {
      print("Error at readAllNotification usecase: $e");
      Exception("Error at readAllNotification usecase: $e");
      rethrow;
    }
  }
}
