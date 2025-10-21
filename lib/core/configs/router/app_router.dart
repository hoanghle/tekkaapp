import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/features/authentication/forget_password/forget_password_page.dart';
import 'package:tekka_flutter_project/features/authentication/login/login_page.dart';
import 'package:tekka_flutter_project/features/authentication/register/register_otp_page.dart';
import 'package:tekka_flutter_project/features/authentication/register/register_page.dart';
import 'package:tekka_flutter_project/features/authentication/reset_password/reset_password.dart';
import 'package:tekka_flutter_project/features/main/home/home_page.dart';
import 'package:tekka_flutter_project/features/main/person/person_page.dart';
import 'package:tekka_flutter_project/features/splash/splash_page.dart';
import 'package:tekka_flutter_project/widgets/my_bottom_nav_bar.dart';

import '../../../features/category/add_attribute_to_category_page.dart';
import '../../../features/category/create_category_page.dart';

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
        builder: (context, state) {
          final String email = state.uri.queryParameters['email'] ?? "";
          return RegisterOTPPage(email: email);
        }),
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
      },
    ),
    ShellRoute(
      builder: (context, state, child) {
        final location = GoRouter.of(context)
            .routerDelegate
            .currentConfiguration
            .uri
            .toString();
        return Scaffold(
          body: child,
          bottomNavigationBar: MyBottomNavBar(currentLocation: location),
        );
      },
      routes: [
        GoRoute(
          name: 'home-page',
          path: '/home',
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          name: 'person-page',
          path: '/person',
          builder: (context, state) => const PersonPage(),
        ),
      ],
    ),
    GoRoute(
      name: 'create-category-page',
      path: '/create-category',
      builder: (context, state) => const CreateCategoryPage(),
    ),
    GoRoute(
        name: 'add-attribute-to-category-page',
        path: '/add-attribute-to-category/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return AddAttributeToCategoryPage(categoryId: id);
        }),
  ],
);
