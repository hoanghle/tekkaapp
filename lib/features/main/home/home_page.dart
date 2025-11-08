import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/home/welcome_section.dart';
import 'package:tekka_flutter_project/widgets/header_action_buttons.dart';
import 'package:tekka_flutter_project/widgets/my_search_button.dart';

import '../../../widgets/home/banner.dart';
import '../../../widgets/product_card.dart';
import 'bloc/home_bloc.dart';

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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        'assets/images/tekka_logo.png',
                        height: 100,
                        filterQuality: FilterQuality.high,
                      ),
                      HeaderActionButtons(
                        showBack: false,
                        showCart: true,
                        showNotification: true,
                        onCart: () => print('🛒 Go to cart'),
                        onNotification: () => print('🔔 Go to notification'),
                      ),
                    ],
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
              SliverPersistentHeader(
                pinned: true,
                delegate: _SearchHeaderDelegate(),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: AppPadding.pageHorizontalPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BlocBuilder<HomeBloc, HomeState>(
                        builder: (context, state) {
                          if (state.isLoadingBanners) {
                            return const SizedBox(
                              height: 160,
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          if (state.banners.isNotEmpty) {
                            return BannerCarousel(banners: state.banners);
                          }
                          return const SizedBox(height: 160);
                        },
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Sản phẩm nổi bật',
                        style: AppTextStyle.montStyle.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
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
                      return const SliverToBoxAdapter(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      );
                    }

                    if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
                      return SliverToBoxAdapter(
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
                          return ProductCard(
                            name: product.name,
                            imageUrl: product.imageUrl ?? 'https://via.placeholder.com/150',
                            price: product.price.toInt(),
                            rating: product.totalScore?.toDouble() ?? 4.5,
                            sold: product.totalSold ?? 0,
                            discount: product.discount ?? 0,
                            onTap: () {},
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
  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColor.whiteColor,
      padding: AppPadding.pageHorizontalPadding,
      alignment: Alignment.center,
      child: MySearchField(
        hintText: 'Tìm kiếm sản phẩm...',
        onChanged: (query) {
          context.read<HomeBloc>().add(HomeEvent.searchProducts(query));
        },
      ),
    );
  }

  @override
  double get maxExtent => 68;
  @override
  double get minExtent => 68;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}
