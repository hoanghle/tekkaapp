import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/features/ai/ai_chat/ai_chat_bot_screen.dart';
import 'package:tekka_flutter_project/features/ai/ai_compare/ai_compare_result_page.dart';
import 'package:tekka_flutter_project/features/ai/ai_compare/ai_compare_selection_page.dart';
import 'package:tekka_flutter_project/features/ai/ai_chat/bloc/ai_agent_bloc.dart';

import 'package:tekka_flutter_project/features/authentication/forget_password/forget_password_page.dart';
import 'package:tekka_flutter_project/features/authentication/login/login_page.dart';
import 'package:tekka_flutter_project/features/authentication/register/register_otp_page.dart';
import 'package:tekka_flutter_project/features/authentication/register/register_page.dart';
import 'package:tekka_flutter_project/features/authentication/reset_password/reset_password.dart';
import 'package:tekka_flutter_project/features/main/noti/bloc/noti_bloc.dart';
import 'package:tekka_flutter_project/features/main/noti/noti_page.dart';
import 'package:tekka_flutter_project/features/main/order/vnp_payment_page.dart';
import 'package:tekka_flutter_project/features/main/product/bloc/product_management/product_management_bloc.dart';
import 'package:tekka_flutter_project/features/main/product/presentation/product_detail_page.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/home_page.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/search_page.dart';
import 'package:tekka_flutter_project/features/person/person_page.dart';
import 'package:tekka_flutter_project/features/main/product/presentation/product_page/product_manager_page.dart';
import 'package:tekka_flutter_project/features/person/logic/attribute_management/attribute_management_bloc.dart';
import 'package:tekka_flutter_project/features/person/logic/category_management/category_management_bloc.dart';
import 'package:tekka_flutter_project/features/person/logic/noti_management/noti_management_bloc.dart';
import 'package:tekka_flutter_project/features/person/logic/update_address/update_address_bloc.dart';
import 'package:tekka_flutter_project/features/person/logic/user_management/user_management_bloc.dart';
import 'package:tekka_flutter_project/features/person/logic/voucher/admin_voucher/admin_voucher_bloc.dart';
import 'package:tekka_flutter_project/features/person/presentation/address/add_address_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/address/address_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/admin/attribute_management_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/admin/category_management_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/admin/voucher/choose_voucher_product_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/admin/voucher/create_voucher_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/admin/user_management_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/admin/banner_management_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/admin/voucher/voucher_management_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/change_password_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/noti/add_users_to_noti_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/noti/noti_management_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/policy_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/profile_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/support_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/voucher/detail_voucher_page.dart';
import 'package:tekka_flutter_project/features/person/presentation/voucher/voucher_page.dart';
import 'package:tekka_flutter_project/features/splash/splash_page.dart';
import 'package:tekka_flutter_project/features/statistics/bloc/statistics_bloc.dart';
import 'package:tekka_flutter_project/features/statistics/statistics_page.dart';
import 'package:tekka_flutter_project/models/ai_agent/product_compare_response.dart';
import 'package:tekka_flutter_project/models/category/category_model.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';
import 'package:tekka_flutter_project/models/user/user_model.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';
import 'package:tekka_flutter_project/widgets/my_bottom_nav_bar.dart';
import 'package:tekka_flutter_project/widgets/my_floating_mascot.dart';
import '../../../features/main/cart/bloc/cart_bloc.dart';
import '../../../features/main/cart/cart_page.dart';
import '../../../features/main/category/bloc/category_bloc.dart';
import '../../../features/main/order/bloc/favorite_bloc.dart';
import '../../../features/main/category/category_page/add_attribute_to_category_page.dart';
import '../../../features/main/category/category_page/create_category_page.dart';
import '../../../features/main/home/bloc/home_bloc.dart';
import '../../../features/main/product/presentation/product_page.dart';
import '../../../features/main/product/presentation/product_page/add_attribute_to_product_page.dart';
import '../../../features/main/product/presentation/product_page/add_product_variant_page.dart';
import '../../../features/main/product/presentation/product_page/create_product_page.dart';
import '../../../features/main/product/presentation/product_page/edit_attribute_to_product_page.dart';
import '../../../features/main/product/presentation/product_page/edit_product_page.dart';
import '../../../features/main/product/presentation/product_page/edit_variant_page.dart';
import '../../../features/main/product/presentation/product_page/product_filter_page.dart';
import '../../../features/main/order/order_page.dart';
import '../../../features/main/order/checkout_page.dart';
import '../../../features/main/order/order_success_page.dart';
import '../../../features/main/order/select_address_page.dart';
import '../../../features/main/order/select_voucher_page.dart';
import '../../../features/person/presentation/favorite-page.dart';
import '../../../models/address/user_address_model.dart';
import '../../../models/product/product_model.dart';
import '../../../models/product/product_temp_info.dart';
import '../../../features/main/product/bloc/product_bloc.dart';
import '../../../models/cart/cart_item_model.dart';

final categoryBloc = CategoryBloc()
  ..add(const CategoryEvent.getAllCategories());

final productBloc = ProductBloc()..add(const ProductEvent.getAllCategories());

final cartBloc = CartBloc();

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
    ),
    GoRoute(
      name: 'create-category-page',
      path: '/category/create',
      builder: (context, state) => const CreateCategoryPage(),
    ),
    GoRoute(
      name: 'add-attribute-to-category-page',
      path: '/category/add-attribute',
      builder: (context, state) => const AddAttributeToCategoryPage(),
    ),
    GoRoute(
      path: '/product-manager',
      name: 'product-manager-page',
      builder: (context, state) => BlocProvider(
        create: (_) => ProductManagementBloc()..add(const ProductManagementEvent.started()),
        child: const ProductManagerPage(),
      ),
    ),
    GoRoute(
      path: '/edit-product/:id',
      name: 'edit-product-page',
      builder: (context, state) {
        final productId = int.parse(state.pathParameters['id']!);
        return BlocProvider(
          create: (_) =>
              ProductBloc()..add(const ProductEvent.getAllCategories()),
          child: EditProductPage(productId: productId),
        );
      },
    ),
    GoRoute(
      path: '/product-filter',
      name: 'product-filter-page',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return ProductFilterPage(
          initialPriceSort: extra?['priceSort'],
          initialRatingSort: extra?['ratingSort'],
          initialIsNewest: extra?['isNewest'] ?? false,
          initialMinPrice: extra?['minPrice'],
          initialMaxPrice: extra?['maxPrice'],
        );
      },
    ),
    GoRoute(
      path: '/edit-attribute-to-product',
      name: 'edit-attribute-to-product-page',
      builder: (context, state) {
        final product = state.extra as Product;
        return BlocProvider(
          create: (_) => ProductBloc(),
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
          create: (_) => ProductBloc(),
          child: EditVariantPage(product: product),
        );
      },
    ),
    GoRoute(
      name: 'product-detail-page',
      path: '/product-detail/:id',
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => ProductBloc()
              ..add(ProductEvent.getProductById(
                  int.parse(state.pathParameters['id']!))),
          ),
          BlocProvider(
            create: (context) => CartBloc()
              ..add(CartEvent.getCart(userId: SessionData.mine?.id ?? 0)),
          ),
          BlocProvider(
            create: (context) => FavoriteBloc(),
          ),
        ],
        child: ProductDetailPage(id: int.parse(state.pathParameters['id']!)),
      ),
    ),
    GoRoute(
      name: 'cart-page',
      path: '/cart',
      builder: (context, state) {
        final userId = SessionData.mine?.id ?? 0;
        return CartPage(userId: userId);
      },
    ),
    GoRoute(
      name: 'favorite-page',
      path: '/favorite',
      builder: (context, state) => BlocProvider(
        create: (_) => FavoriteBloc(),
        child: const FavoritePage(),
      ),
    ),
    GoRoute(
      name: 'checkout-page',
      path: '/checkout',
      builder: (context, state) {
        final selectedItems = state.extra as List<CartItem>;
        return CheckoutPage(selectedItems: selectedItems);
      },
    ),
    GoRoute(
      name: 'vnp-payment-page',
      path: '/vnp-payment',
      builder: (context, state) {
        final paymentUrl = state.uri.queryParameters['paymentUrl'] ?? '';
        return VnpPaymentPage(paymentUrl: paymentUrl);
      },
    ),
    GoRoute(
      name: 'order-success-page',
      path: '/order-success',
      builder: (context, state) => const OrderSuccessPage(),
    ),
    GoRoute(
      name: 'select-address-page',
      path: '/select-address',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final addresses = extra['addresses'] as List<UserAddress>;
        final selectedAddress = extra['selectedAddress'] as UserAddress?;
        return SelectAddressPage(
          addresses: addresses,
          selectedAddress: selectedAddress,
        );
      },
    ),
    GoRoute(
      name: 'select-voucher-page',
      path: '/select-voucher',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final selectedVoucher = extra['selectedVoucher'] as Voucher?;
        final orderTotal = extra['orderTotal'] as double;
        final productIds = extra['productIds'] as List<int>;
        return SelectVoucherPage(
          selectedVoucher: selectedVoucher,
          orderTotal: orderTotal,
          productIds: productIds,
        );
      },
    ),
    ShellRoute(
      builder: (context, state, child) {
        return BlocProvider.value(
          value: productBloc,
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
        final showFab = (location.startsWith('/home') ||
                location.startsWith('/product') ||
                location.startsWith('/product-detail')) &&
            SessionData.mine != null; // user must login to use chat bot
        final size = MediaQuery.of(context).size;
        return BlocProvider.value(
          value: cartBloc,
          child: Scaffold(
            body: Stack(
              children: [
                child,
                if (showFab)
                  MyFloatingMascot(
                    onTap: () async {
                      await showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        constraints: BoxConstraints(
                          maxHeight: size.height * 0.8,
                        ),
                        builder: (context) => BlocProvider(
                          create: (context) => AiAgentBloc()
                            ..add(AiAgentEvent.getChatHistory(
                                SessionData.mine!.id)),
                          child: const AIChatBotScreen(),
                        ),
                      );
                    },
                  ),
              ],
            ),
            bottomNavigationBar: MyBottomNavBar(currentLocation: location),
          ),
        );
      },
      routes: [
        GoRoute(
          name: 'home-page',
          path: '/home',
          builder: (context, state) => BlocProvider(
            create: (context) => HomeBloc()..add(const HomeEvent.started()),
            child: const HomePage(),
          ),
        ),
        GoRoute(
          name: 'search-page',
          path: '/search',
          builder: (context, state) {
            final initialQuery = state.uri.queryParameters['query'];
            final categoryIdStr = state.uri.queryParameters['categoryId'];
            final categoryName = state.uri.queryParameters['categoryName'];
            
            final categoryId = categoryIdStr != null ? int.tryParse(categoryIdStr) : null;
            
            return SearchPage(
              initialQuery: initialQuery,
              categoryId: categoryId,
              categoryName: categoryName,
            );
          },
        ),
        GoRoute(
          name: 'product-page',
          path: '/product',
          builder: (context, state) {
            final categoryIdStr = state.uri.queryParameters['categoryId'];
            final categoryId = categoryIdStr != null ? int.tryParse(categoryIdStr) : null;
            
            return BlocProvider(
              create: (_) =>
                  ProductBloc()..add(const ProductEvent.getAllCategories()),
              child: ProductPage(categoryId: categoryId),
            );
          },
        ),
        GoRoute(
          name: 'order-page',
          path: '/order',
          builder: (context, state) => const OrderPage(),
        ),
        GoRoute(
          name: 'person-page',
          path: '/person',
          builder: (context, state) {
            final UserRole userRole =
                SessionData.mine?.role ?? UserRole.customer;
            return PersonPage(userRole: userRole);
          },
        ),
        GoRoute(
          name: 'statistics-page',
          path: '/statistics',
          builder: (context, state) {
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) => StatisticsBloc(),
                ),
                BlocProvider(
                  create: (context) => CategoryBloc(),
                ),
              ],
              child: const StatisticsPage(),
            );
          },
        ),
      ],
    ),
    GoRoute(
      name: 'policy-page',
      path: '/policy',
      builder: (context, state) => const PolicyPage(),
    ),
    GoRoute(
      name: 'support-page',
      path: '/support',
      builder: (context, state) => const SupportPage(),
    ),
    GoRoute(
      name: 'profile-page',
      path: '/profile',
      builder: (context, state) {
        final User currentUser = state.extra as User;
        final bool isAdminAccess = SessionData.mine?.role == UserRole.admin;
        return ProfilePage(
            currentUser: currentUser, isAdminAccess: isAdminAccess);
      },
    ),
    GoRoute(
      name: 'user-management-page',
      path: '/user-management',
      builder: (context, state) {
        return BlocProvider(
          create: (context) =>
              UserManagementBloc()..add(const UserManagementEvent.getUsers()),
          child: const UserManagementPage(),
        );
      },
    ),
    GoRoute(
      name: 'change-password-page',
      path: '/change-password',
      builder: (context, state) {
        return const ChangePasswordPage();
      },
    ),
    GoRoute(
      name: 'address-page',
      path: '/address',
      builder: (context, state) {
        return BlocProvider(
          create: (context) => UpdateAddressBloc()
            ..add(UpdateAddressEvent.getAllUserAddress(
                SessionData.mine?.id ?? 0)),
          child: const AddressPage(),
        );
      },
      routes: [
        GoRoute(
          name: 'add-address-page',
          path: '/add-address',
          builder: (context, state) {
            final bloc = state.extra as UpdateAddressBloc;
            final receiverName =
                state.uri.queryParameters['receiverName'] ?? "";
            final receiverPhone =
                state.uri.queryParameters['receiverPhone'] ?? "";
            final provinceName =
                state.uri.queryParameters['provinceName'] ?? "";
            final districtName =
                state.uri.queryParameters['districtName'] ?? "";
            final wardName = state.uri.queryParameters['wardName'] ?? "";
            final detailedAddress =
                state.uri.queryParameters['receiverAddress'] ?? "";
            final addressId = state.uri.queryParameters['addressId'] ?? "";
            final provinceCode =
                state.uri.queryParameters['provinceCode'] ?? "";
            final districtCode =
                state.uri.queryParameters['districtCode'] ?? "";
            final wardCode = state.uri.queryParameters['wardCode'] ?? "";
            final isDefault = state.uri.queryParameters['isDefault'] ?? "0";
            return BlocProvider.value(
              value: bloc..add(const UpdateAddressEvent.getAddress()),
              child: AddAddressPage(
                receiverName: receiverName,
                receiverPhone: receiverPhone,
                provinceName: provinceName,
                districtName: districtName,
                wardName: wardName,
                detailedAddress: detailedAddress,
                addressId: addressId == "" ? -1 : int.parse(addressId),
                provinceCode: provinceCode,
                districtCode: districtCode,
                wardCode: wardCode,
                isDefault: isDefault == ""
                    ? false
                    : int.parse(isDefault) == 1
                        ? true
                        : false,
              ),
            );
          },
        ),
      ],
    ),
    GoRoute(
      name: 'voucher-page',
      path: '/voucher',
      builder: (context, state) {
        return const VoucherPage();
      },
      routes: [
        GoRoute(
          name: 'detail-voucher-page',
          path: '/detail-voucher',
          builder: (context, state) {
            final voucher = state.extra as Voucher;
            return DetailedVoucherPage(voucher: voucher);
          },
        ),
      ],
    ),
    GoRoute(
      name: 'banner-management-page',
      path: '/banner-management',
      builder: (context, state) {
        return const BannerManagementPage();
      },
    ),
    GoRoute(
      name: 'voucher-management-page',
      path: '/voucher-management',
      builder: (context, state) {
        return const VoucherManagementPage();
      },
      routes: [
        GoRoute(
          name: 'create-voucher-page',
          path: '/create-voucher',
          builder: (context, state) {
            final res = state.extra as Map<String, dynamic>;
            final AdminVoucherBloc adminVoucherBloc = res['bloc'];
            final Voucher? voucher = res['voucher'];
            final bool isCreateAgain = res['isCreateAgain'] ?? false;
            return BlocProvider.value(
              value: adminVoucherBloc,
              child: CreateVoucherPage(
                voucher: voucher,
                isCreateAgain: isCreateAgain,
              ),
            );
          },
          routes: [
            GoRoute(
              name: 'apply-voucher-scope-page',
              path: '/apply-voucher-scope',
              builder: (context, state) {
                final Map<String, dynamic> body =
                    state.extra as Map<String, dynamic>;
                final AdminVoucherBloc adminVoucherBloc = body['bloc'];
                final List<int>? productIds = body['product_ids'];
                return BlocProvider.value(
                  value: adminVoucherBloc
                    ..add(const AdminVoucherEvent.getAllProducts()),
                  child: ApplyVoucherScopePage(productIds: productIds),
                );
              },
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      name: 'category-management-page',
      path: '/category-managemet',
      builder: (context, state) {
        return BlocProvider(
          create: (context) => CategoryManagementBloc()
            ..add(const CategoryManagementEvent.started()),
          child: const CategoryManagementPage(),
        );
      },
    ),
    GoRoute(
      name: 'attribute-management-page',
      path: '/attribute-management',
      builder: (context, state) {
        return BlocProvider(
          create: (context) => AttributeManagementBloc()
            ..add(const AttributeManagementEvent.started()),
          child: const AttributeManagementPage(),
        );
      },
    ),
    GoRoute(
      name: 'noti-page',
      path: '/noti',
      builder: (context, state) => BlocProvider(
        create: (context) => NotiBloc()..add(const NotiEvent.started()),
        child: const NotiPage(),
      ),
    ),
    GoRoute(
        name: 'noti-management-page',
        path: '/noti-management',
        builder: (context, state) {
          return BlocProvider(
            create: (context) =>
                NotiManagementBloc()..add(const NotiManagementEvent.started()),
            child: const NotiManagementPage(),
          );
        },
        routes: [
          GoRoute(
            name: 'add-users-for-noti-page',
            path: '/add-users-for-noti',
            builder: (context, state) {
              final result = state.extra as Map<String, dynamic>;
              final selectedUserIds = result['selectedUserIds'] as List<int>?;
              final bloc = result['bloc'] as NotiManagementBloc;
              return BlocProvider.value(
                value: bloc..add(const NotiManagementEvent.getAllUsers()),
                child: AddUsersToNotiPage(
                  selectedUserIds: selectedUserIds,
                ),
              );
            },
          ),
        ]),
    GoRoute(
      name: 'ai-compare-selection-page',
      path: '/ai-compare-selection',
      builder: (context, state) {
        final categories = state.extra as List<Category>;
        return AiCompareSelectionPage(categories: categories);
      },
    ),
    GoRoute(
      name: 'ai-compare-result-page',
      path: '/ai-compare-result',
      builder: (context, state) {
        final result = state.extra as Map<String, dynamic>;
        final products = result["products"] as List<ProductCompareResponse>;
        final aiMessage = result["aiMessage"] as String;
        return AiCompareResultScreen(
          products: products,
          aiMessage: aiMessage,
        );
      },
    ),
  ],
);
