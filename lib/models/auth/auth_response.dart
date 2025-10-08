import 'package:tekka_flutter_project/models/user/user_model.dart';

class AuthResponse {
  final bool status;
  final String message;
  final int statusCode;
  final User? user;

  AuthResponse({
    required this.status,
    required this.message,
    required this.user,
    required this.statusCode,
  });
}