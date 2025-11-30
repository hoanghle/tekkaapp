import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/api_service.dart';
import 'package:tekka_flutter_project/core/services/firebase_management.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';
import 'package:tekka_flutter_project/models/user/user_model.dart';
import 'package:tekka_flutter_project/usecases/user_usecase.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final UserUsecases _userUsecases = UserUsecases();

  @override
  void initState() {
    _checkLogin();
    super.initState();
  }

  Future<void> _checkLogin() async {
    final token = await SessionData.token();
    if (token.isEmpty) {
      Future.delayed(const Duration(seconds: 1), () {
        context.goNamed('home-page');
      });
    } else {
      ApiService.authorizeHeader(token);
      final User? user = await _userUsecases.getProfileByToken(token);
      if (user != null && user.verified == 1) {
        SessionData.login(token, user.toJson());
        await FirebaseManagementService().initFCM(token);
        if (SessionData.mine != null && SessionData.mine!.role == UserRole.admin) {
          context.goNamed('statistics-page');
        } else {
          context.goNamed('home-page');
        }
      } else {
        SessionData.logout();
        context.goNamed('login-page');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(AppString.logoApp, height: 250),
            const CircularProgressIndicator(
              color: AppColor.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}
