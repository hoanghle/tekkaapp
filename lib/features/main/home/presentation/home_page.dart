import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/core/utils/login_helper.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/widgets/my_search_bar.dart';
import 'package:tekka_flutter_project/widgets/home/welcome_section.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';
import 'package:tekka_flutter_project/widgets/my_search_button.dart';
import 'package:tekka_flutter_project/widgets/product_shimmer.dart';

import '../../../../widgets/home/banner.dart';
import '../../../../widgets/product_card.dart';
import '../bloc/home_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final bloc = BlocProvider.of<HomeBloc>(context, listen: false);
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      bloc.add(const HomeEvent.fetchMore());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            backgroundColor: AppColor.whiteColor,
            surfaceTintColor: AppColor.whiteColor,
            elevation: 0,
            toolbarHeight: 80,
            automaticallyImplyLeading: false,
            titleSpacing: 0,
            title: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: BlocBuilder<HomeBloc, HomeState>(
                builder: (context, state) {
                  return Row(
                    children: [
                      Image.asset(
                        'assets/images/tekka_logo.png',
                        height: 100,
                        filterQuality: FilterQuality.high,
                      ),
                      const Spacer(),
                      state.cartLength <= 0
                          ? MyIconButton(
                              iconUrl: AppString.cart,
                              size: 32,
                              onTap: () async {
                                if (SessionData.mine != null) {
                                  final bool shouldRefresh =
                                      await context.pushNamed("cart-page") ??
                                          false;
                                  if (shouldRefresh) {
                                    context
                                        .read<HomeBloc>()
                                        .add(const HomeEvent.fetchCartLength());
                                  }
                                } else {
                                  showLoginRequiredDialog(context, onLogin: () {
                                    context.pushNamed('login-page');
                                  });
                                }
                              },
                            )
                          : Stack(
                              children: [
                                MyIconButton(
                                  iconUrl: AppString.cart,
                                  size: 32,
                                  onTap: () async {
                                    if (SessionData.mine != null) {
                                      final bool shouldRefresh = await context
                                              .pushNamed("cart-page") ??
                                          false;
                                      if (shouldRefresh) {
                                        context.read<HomeBloc>().add(
                                            const HomeEvent.fetchCartLength());
                                      }
                                    } else {
                                      showLoginRequiredDialog(context,
                                          onLogin: () {
                                        context.pushNamed('login-page');
                                      });
                                    }
                                  },
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    height: 16,
                                    width: 16,
                                    decoration: const BoxDecoration(
                                      color: AppColor.alertColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        state.cartLength.toString(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColor.whiteColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      const SizedBox(width: 24),
                      state.unreadNotiLength <= 0
                          ? MyIconButton(
                              iconUrl: AppString.bellIcon,
                              size: 32,
                              onTap: () async {
                                if (SessionData.mine != null) {
                                  final bool shouldRefresh =
                                      await context.pushNamed("noti-page") ??
                                          false;
                                  if (shouldRefresh) {
                                    context.read<HomeBloc>().add(const HomeEvent
                                        .fetchUnreadNotiLength());
                                  }
                                } else {
                                  showLoginRequiredDialog(context, onLogin: () {
                                    context.pushNamed('login-page');
                                  });
                                }
                              },
                            )
                          : Stack(
                              children: [
                                MyIconButton(
                                  iconUrl: AppString.bellIcon,
                                  size: 32,
                                  onTap: () async {
                                    if (SessionData.mine != null) {
                                      final bool shouldRefresh = await context
                                              .pushNamed("noti-page") ??
                                          false;
                                      if (shouldRefresh) {
                                        context.read<HomeBloc>().add(
                                            const HomeEvent
                                                .fetchUnreadNotiLength());
                                      }
                                    } else {
                                      showLoginRequiredDialog(context,
                                          onLogin: () {
                                        context.pushNamed('login-page');
                                      });
                                    }
                                  },
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    height: 16,
                                    width: 16,
                                    decoration: const BoxDecoration(
                                      color: AppColor.alertColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        state.unreadNotiLength.toString(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColor.whiteColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      // HeaderActionButtons(
                      //   showBack: false,
                      //   showCart: true,
                      //   showNotification: true,
                      //   onCart: () => context.pushNamed("cart-page"),
                      //   onNotification: () => print('Go to notification'),
                      // ),
                    ],
                  );
                },
              ),
            ),
            bottom: const PreferredSize(
              preferredSize: Size.zero,
              child: SizedBox.shrink(),
            ),
          ),
          const SliverToBoxAdapter(
            child: WelcomeSection(),
          ),
          BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              return SliverPersistentHeader(
                pinned: true,
                delegate: _SearchHeaderDelegate(state.trendingSuggestions),
              );
            },
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: AppPadding.pageHorizontalPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  BlocBuilder<HomeBloc, HomeState>(
                    builder: (context, state) {
                      if (state.isLoadingBanners) {
                        return Shimmer.fromColors(
                          baseColor: Colors.grey.shade200,
                          highlightColor: Colors.grey.shade50,
                          child: Container(
                            width: double.infinity,
                            height: 160,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      }

                      if (state.banners.isNotEmpty) {
                        return BannerCarousel(banners: state.banners);
                      }
                      return const SizedBox(height: 160);
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Sản phẩm nổi bật:',
                    style: AppTextStyle.lableStyle.copyWith(
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                final products = state.products;

                if (state.isLoadingProducts && products.isEmpty) {
                  return SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.56,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => const ProductCardShimmer(),
                      childCount: 8,
                    ),
                  );
                }

                if (state.errorMessage != null &&
                    state.errorMessage!.isNotEmpty) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text('Đã xảy ra lỗi khi tải sản phẩm'),
                      ),
                    ),
                  );
                }

                if (products.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text('Không có sản phẩm nào'),
                      ),
                    ),
                  );
                }

                return SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.56,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = products[index];
                      int displayPrice = product.price;

                      if (product.variants != null &&
                          product.variants!.isNotEmpty) {
                        final variantPrices = product.variants!
                            .where((v) => v.price != null)
                            .map((v) => v.price!)
                            .toList();
                        if (variantPrices.isNotEmpty) {
                          displayPrice =
                              variantPrices.reduce((a, b) => a < b ? a : b);
                        }
                      }

                      return ProductCard(
                        name: product.name,
                        imageUrl: product.imageUrl ??
                            'https://via.placeholder.com/150',
                        price: displayPrice,
                        rating: product.totalScore,
                        sold: product.totalSold,
                        discount: product.discount,
                        onTap: () async {
                          final bool shouldRefresh = await context.pushNamed(
                                  "product-detail-page",
                                  pathParameters: {
                                    "id": product.id.toString()
                                  }) ??
                              false;
                          if (shouldRefresh) {
                            context
                                .read<HomeBloc>()
                                .add(const HomeEvent.fetchCartLength());
                          }
                        },
                      );
                    },
                    childCount: products.length,
                  ),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                if (state.isLoadingProducts && state.products.isNotEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        'Đang tải...',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  );
                }

                if (!state.hasMore && state.products.isNotEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        'Hết sản phẩm rồi',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  final List<String> suggestions;

  _SearchHeaderDelegate(this.suggestions);

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColor.whiteColor,
      padding: AppPadding.pageHorizontalPadding,
      alignment: Alignment.center,
      child: MySearchBar(
        suggestions: suggestions,
      ),
    );
  }

  @override
  double get maxExtent => 68;
  @override
  double get minExtent => 68;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}
