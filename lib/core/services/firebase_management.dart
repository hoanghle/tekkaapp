import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tekka_flutter_project/core/configs/api/api_urls.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/core/services/local_notification_service.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';

class FirebaseManagementService {
  final messageFirebaseService = FirebaseMessaging.instance;

  Future<void> initFCM(String accessToken) async {
    try {
      await messageFirebaseService.requestPermission();
      String token = await getCurrentFCMToken();
      if (token == "" || token.isEmpty) {
        final newToken = await getNewFCMToken();
        ApiService.authorizeHeader(accessToken);
        final Response response = await ApiService().post(
          ApiUrls().apiCreateFCMToken(),
          {
            "token": newToken,
            "user_id": SessionData.mine!.id,
          },
        );
        final Map<String, dynamic> data = json.decode(response.body);
        print("create fcm token: ${data["message"]}");
      } else {
        print("fcm token: $token");
      }
    } catch (e) {
      print("Error at initFCM: $e");
      Exception("Error at initFCM: $e");
    }

    FirebaseMessaging.onMessage.listen(_handleNotification);
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print("Notification clicked: ${message.notification?.title}");
    });
  }

  Future<void> _handleNotification(RemoteMessage message) async {
    print("onMessage: $message");
    await LocalNotificationService.showNotification(message);
  }

  Future<String?> _getFCMTokenDevice() async {
    return await FirebaseMessaging.instance.getToken();
  }

  Future<String> getCurrentFCMToken() async {
    SharedPreferences _prefs = await SharedPreferences.getInstance();
    String token = _prefs.getString('TOKEN_FCM_DEVICE') ?? '';
    return token;
  }

  Future<String?> getNewFCMToken() async {
    SharedPreferences _prefs = await SharedPreferences.getInstance();
    String? token = await _getFCMTokenDevice();
    await _prefs.setString('TOKEN_FCM_DEVICE', token ?? '');
    return token;
  }

  Future<void> deleteFCMToken() async {
    SharedPreferences _prefs = await SharedPreferences.getInstance();
    await _prefs.remove('TOKEN_FCM_DEVICE');
  }
}
