import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/models/user/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionData {
  static User? _mine;

  static User? get mine => _mine;

  static Future<void> setToken(String token) async {
    SharedPreferences _prefs = await SharedPreferences.getInstance();
    await _prefs.setString('token', token);
  }

  static Future<String> token() async {
    SharedPreferences _prefs = await SharedPreferences.getInstance();
    String token = _prefs.getString('token') ?? '';
    return token;
  }

  static Future<void> logout() async {
    await setToken('');
    ApiService.unauthorizeHeader();
  }

  static Future<void> login(String token, Map<String, dynamic> data) async {
    final User myInformation = User.fromJson(data);
    _mine = myInformation;
    print("username: ${myInformation.username}");
    print("role: ${myInformation.role.name}");
    ApiService.authorizeHeader(token);
    await setToken(token);
  }
}