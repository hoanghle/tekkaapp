import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/features/authentication/forget_password/forget_password_page.dart';
import 'package:tekka_flutter_project/features/authentication/login/login_page.dart';
import 'package:tekka_flutter_project/features/authentication/register/register_otp_page.dart';
import 'package:tekka_flutter_project/features/authentication/register/register_page.dart';
import 'package:tekka_flutter_project/features/authentication/reset_password/reset_password.dart';
import 'package:tekka_flutter_project/features/main/home/home_page.dart';
import 'package:tekka_flutter_project/features/splash/splash_page.dart';

final GoRouter routers = GoRouter(
  routes: [
    GoRoute(
      name: 'splash-page',
      path: '/',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      name: 'home-page',
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      name: 'login-page',
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      name: 'register-page',
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      name: 'register-otp-page',
      path: '/register-otp',
      //builder: (context, state) => const RegisterOTPPage(),
      builder: (context, state){
        final String email = state.uri.queryParameters['email'] ?? "";
        return RegisterOTPPage(email: email);
      }
    ),
    GoRoute(
      name: 'forget-password-page',
      path: '/forget-password',
      builder: (context, state) => const ForgetPasswordPage(),
    ),
    GoRoute(
      name: 'reset-password-page',
      path: '/reset-password',
      builder: (context, state) {
        final String email = state.uri.queryParameters['email'] ?? "";
        return ResetPasswordPage(email: email);
      } ,
    ),
  ],
);
