import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:tekka_flutter_project/features/authentication/forget_password/forget_password_page.dart';
import 'package:tekka_flutter_project/features/authentication/login/login_page.dart';
import 'package:tekka_flutter_project/features/authentication/register/register_otp_page.dart';
import 'package:tekka_flutter_project/features/authentication/register/register_page.dart';
import 'package:tekka_flutter_project/features/authentication/reset_password/reset_password.dart';
import 'package:tekka_flutter_project/features/main/category/product_detail_page.dart';
import 'package:tekka_flutter_project/features/main/home/home_page.dart';
import 'package:tekka_flutter_project/features/main/person/person_page.dart';
import 'package:tekka_flutter_project/features/splash/splash_page.dart';
import 'package:tekka_flutter_project/widgets/my_bottom_nav_bar.dart';
import '../../../features/main/category/category_page/add_attribute_to_category_page.dart';
import '../../../features/main/category/product_page/add_attribute_to_product_page.dart';
import '../../../features/main/category/product_page/add_product_variant_page.dart';
import '../../../features/main/category/bloc/category_bloc.dart';
import '../../../features/main/category/category_page/create_category_page.dart';
import '../../../features/main/category/product_page/create_product_page.dart';
import '../../../features/main/category/product_page.dart';
import '../../../features/main/category/product_page/edit_attribute_to_product_page.dart';
import '../../../features/main/category/product_page/edit_product_page.dart';
import '../../../features/main/category/product_page/edit_variant_page.dart';
import '../../../features/main/category/product_page/product_manager_page.dart';
import '../../../features/main/home/bloc/home_bloc.dart';
import '../../../models/product/product_model.dart';
import '../../../models/product/product_temp_info.dart';

final categoryBloc = CategoryBloc()..add(const CategoryEvent.getAllCategories());

final GoRouter routers = GoRouter(
  routes: [
    GoRoute(
      name: 'splash-page',
      path: '/',
      builder: (context, state) => const SplashPage(),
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
        final email = state.uri.queryParameters['email'] ?? '';
        return RegisterOTPPage(email: email);
      },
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
        final email = state.uri.queryParameters['email'] ?? '';
        return ResetPasswordPage(email: email);
      },
    ),
    GoRoute(
      path: '/category',
      builder: (context, state) => BlocProvider(
        create: (_) =>
        CategoryBloc()..add(const CategoryEvent.getAllCategories()),
        child: const ProductPage(),
      ),
      routes: [
        GoRoute(
          name: 'create-category-page',
          path: 'create',
          builder: (context, state) => BlocProvider(
            create: (_) => CategoryBloc()..add(const CategoryEvent.getAllCategories()),
            child: const CreateCategoryPage(),
          ),
        ),
        GoRoute(
          name: 'add-attribute-to-category-page',
          path: 'add-attribute/:id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            final parentId = int.tryParse(state.uri.queryParameters['parentId'] ?? '0') ?? 0;

            final event = parentId > 0
                ? CategoryEvent.getAttributesByCategory(parentId)
                : const CategoryEvent.getAllAttributes();
            
            return BlocProvider(
              create: (_) => CategoryBloc()..add(event),
              child: AddAttributeToCategoryPage(categoryId: id),
            );
          },
        ),

      ],
    ),
    GoRoute(
      path: '/product-manager',
      name: 'product-manager-page',
      builder: (context, state) => BlocProvider(
        create: (_) => CategoryBloc()..add(const CategoryEvent.getAllProducts()),
        child: const ProductManagerPage(),
      ),
    ),
    GoRoute(
      path: '/edit-product/:id',
      name: 'edit-product-page',
      builder: (context, state) {
        final productId = int.parse(state.pathParameters['id']!);
        return BlocProvider(
          create: (_) => CategoryBloc()..add(const CategoryEvent.getAllCategories()),
          child: EditProductPage(productId: productId),
        );
      },
    ),
    GoRoute(
      path: '/edit-attribute-to-product',
      name: 'edit-attribute-to-product-page',
      builder: (context, state) {
        final product = state.extra as Product;
        return BlocProvider(
          create: (_) => CategoryBloc(),
          child: EditAttributeToProductPage(product: product),
        );
      },
    ),
    GoRoute(
      path: '/edit-variant',
      name: 'edit-variant-page',
      builder: (context, state) {
        final product = state.extra as Product;
        return BlocProvider(
          create: (_) => CategoryBloc(),
          child: EditVariantPage(product: product),
        );
      },
    ),
    GoRoute(
      name: 'product-detail-page',
      path: '/product-detail/:id',
      builder: (context, state) => BlocProvider(
          create: (context) => CategoryBloc()..add(CategoryEvent.getProductById(int.parse(state.pathParameters['id']!))),
          child: ProductDetailPage(id: int.parse(state.pathParameters['id']!)),
      ),
    ),

    ShellRoute(
      builder: (context, state, child) {
        return BlocProvider.value(
          value: categoryBloc,
          child: child,
        );
      },
      routes: [
        GoRoute(
          name: 'create-product-page',
          path: '/product-flow/create',
          builder: (context, state) => const CreateProductPage(),
        ),
        GoRoute(
          name: 'add-attribute-to-product-page',
          path: '/product-flow/add-attribute',
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            final tempInfo = data["tempInfo"] as ProductTempInfo;
            final attributes = (data["attributes"] as List)
                .map((e) => Map<String, dynamic>.from(e))
                .toList();

            return AddAttributeToProductPage(
              tempInfo: tempInfo,
              attributes: attributes,
            );
          },
        ),
        GoRoute(
          name: 'add-product-variant-page',
          path: '/add-product-variant',
          builder: (context, state) {
            final tempInfo = state.extra as ProductTempInfo;
            return AddProductVariantPage(tempInfo: tempInfo);
          },
        ),
      ],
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
          builder: (context, state) => BlocProvider(
            create: (context) => HomeBloc()
              ..add(const HomeEvent.getHomeBanners())
              ..add(const HomeEvent.fetchInitial()),
            child: const HomePage(),
          ),
        ),
        GoRoute(
          name: 'product-page',
          path: '/product',
          builder: (context, state) {
            return BlocProvider(
              create: (_) => CategoryBloc()..add(const CategoryEvent.getAllCategories()),
              child: const ProductPage(),
            );
          },
        ),
        GoRoute(
          name: 'person-page',
          path: '/person',
          builder: (context, state) => const PersonPage(),
        ),
      ],
    ),
  ],
);
