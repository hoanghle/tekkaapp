import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/role/user_role.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';
import 'package:tekka_flutter_project/widgets/product_shimmer.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/constants/ui_values.dart';
import '../../../../models/category/category_model.dart';
import '../../../../widgets/my_search_button.dart';
import '../../../../widgets/product_card.dart';
import '../bloc/product_bloc.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _categoryScrollController = ScrollController();
  final ScrollController _productScrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    context
        .read<ProductBloc>()
        .add(const ProductEvent.getAllCategoriesAndProducts());

    _productScrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<ProductBloc>().add(const ProductEvent.loadMoreProducts());
    }
  }

  bool get _isBottom {
    if (!_productScrollController.hasClients) return false;
    final maxScroll = _productScrollController.position.maxScrollExtent;
    final currentScroll = _productScrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _categoryScrollController.dispose();
    _productScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size myScreen = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: BlocBuilder<ProductBloc, ProductState>(
        buildWhen: (previous, current) {
          return current is! Loading;
        },
        builder: (context, state) {
          final parentCategories = state.parentCategories ?? [];
          final subCategories = state.subCategories ?? [];
          final products = state.products ?? [];
          final selectedParentId = state.selectedParentId;
          final selectedChildId = state.selectedChildId;

          final allCategories = [
            Category(id: -1, name: "Tất cả"),
            ...parentCategories,
          ];

          return Padding(
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 36),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (SessionData.mine?.role == UserRole.admin)
                      PopupMenuButton<String>(
                        color: AppColor.whiteColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          side: const BorderSide(
                            color: AppColor.primaryColor,
                            width: 0.8,
                          ),
                        ),
                        offset: const Offset(40, 25),
                        onSelected: (value) {
                          if (value == 'category') {
                            context.pushNamed('create-category-page');
                          } else if (value == 'product') {
                            context.pushNamed('create-product-page');
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'category',
                            child: Center(
                              child: Text(
                                'Thêm danh mục',
                                style: AppTextStyle.contentStyle,
                              ),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'product',
                            child: Center(
                              child: Text(
                                'Thêm sản phẩm',
                                style: AppTextStyle.contentStyle,
                              ),
                            ),
                          ),
                        ],
                        icon: Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: SvgPicture.asset(
                            AppString.addIcon,
                            width: 24,
                            height: 24,
                            colorFilter: const ColorFilter.mode(
                              AppColor.primaryColor,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    if (SessionData.mine?.role == UserRole.admin)
                      InkWell(
                        borderRadius: BorderRadius.circular(50),
                        onTap: () => context.pushNamed('product-manager-page'),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: SvgPicture.asset(
                            AppString.pencilIconSvg,
                            width: 24,
                            height: 24,
                            colorFilter: const ColorFilter.mode(
                              AppColor.primaryColor,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: AppPadding.pageHorizontalPadding,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Danh mục sản phẩm".toUpperCase(),
                        style: AppTextStyle.montStyle.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColor.blackColor,
                        ),
                      ),
                      Visibility(
                        visible: SessionData.mine != null &&
                            SessionData.mine!.role == UserRole.customer,
                        child: MyIconButton(
                          iconUrl: AppString.aiSparkleIcon,
                          size: 32,
                          onTap: () {
                            final List<Category> categories =
                                allCategories.sublist(1, allCategories.length);
                            context.pushNamed(
                              'ai-compare-selection-page',
                              extra: categories,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: AppPadding.pageHorizontalPadding,
                  child: SizedBox(
                    height: 40,
                    child: ListView.separated(
                      key: const PageStorageKey('category_list'),
                      controller: _categoryScrollController,
                      scrollDirection: Axis.horizontal,
                      itemCount: allCategories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final category = allCategories[index];
                        final isSelected = category.id == -1
                            ? selectedParentId == null
                            : (category.id == selectedParentId ||
                                category.id == selectedChildId);

                        return GestureDetector(
                          onTap: () {
                            if (category.id == -1) {
                              context
                                  .read<ProductBloc>()
                                  .add(const ProductEvent.getAllProducts());
                            } else { 
                              context.read<ProductBloc>().add(
                                  ProductEvent.getProductsByCategory(
                                      category.id));
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColor.primaryColor
                                  : AppColor.secondaryColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                category.name,
                                style: AppTextStyle.montStyle.copyWith(
                                  color: isSelected
                                      ? AppColor.whiteColor
                                      : AppColor.blackColor,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (selectedParentId != null && selectedParentId != -1)
                  Builder(
                    builder: (context) {
                      final subList = subCategories
                          .where((c) => c.parentId == selectedParentId)
                          .toList();

                      if (subList.isEmpty) return const SizedBox.shrink();

                      return Padding(
                        padding: AppPadding.pageHorizontalPadding,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          width: myScreen.width * 0.52,
                          decoration: BoxDecoration(
                            color: AppColor.whiteColor,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: AppColor.primaryColor.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              isExpanded: true,
                              value: selectedChildId,
                              hint: Text(
                                'Chọn danh mục con',
                                style: AppTextStyle.montStyle.copyWith(
                                  color: AppColor.blackColor.withOpacity(0.6),
                                  fontSize: 14,
                                ),
                              ),
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColor.primaryColor,
                              ),
                              dropdownColor: AppColor.whiteColor,
                              borderRadius: BorderRadius.circular(12),
                              items: subList.map((sub) {
                                return DropdownMenuItem<int>(
                                  value: sub.id,
                                  child: Text(
                                    sub.name,
                                    style: AppTextStyle.montStyle.copyWith(
                                      color: AppColor.blackColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  context.read<ProductBloc>().add(
                                      ProductEvent.getProductsByCategory(
                                          value));
                                }
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                if (selectedParentId != null && selectedParentId != -1)
                  Builder(
                    builder: (context) {
                      final subList = subCategories
                          .where((c) => c.parentId == selectedParentId)
                          .toList();
                      return subList.isEmpty
                          ? const SizedBox.shrink()
                          : const SizedBox(height: 12);
                    },
                  ),
                Padding(
                  padding: AppPadding.pageHorizontalPadding,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: MySearchField(
                          hintText: 'Tìm kiếm sản phẩm...',
                          controller: _searchController,
                          margin: EdgeInsets.zero,
                          onChanged: (query) {
                            if (_debounce?.isActive ?? false)
                              _debounce!.cancel();

                            _debounce =
                                Timer(const Duration(milliseconds: 500), () {
                              final bloc = context.read<ProductBloc>();
                              final currentState = bloc.state;
                              final currentSelectedChildId =
                                  currentState.selectedChildId;
                              final currentSelectedParentId =
                                  currentState.selectedParentId;

                              if (query.trim().isEmpty) {
                                final currentCategoryId =
                                    currentSelectedChildId ??
                                        currentSelectedParentId;
                                if (currentCategoryId != null) {
                                  bloc.add(
                                    ProductEvent.getProductsByCategory(
                                        currentCategoryId),
                                  );
                                } else {
                                  bloc.add(
                                    const ProductEvent.getAllProducts(),
                                  );
                                }
                              } else {
                                bloc.add(
                                  ProductEvent.searchProducts(
                                    query: query.trim(),
                                    categoryId: currentSelectedChildId ??
                                        currentSelectedParentId ??
                                        0,
                                  ),
                                );
                              }
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 15),
                      BlocBuilder<ProductBloc, ProductState>(
                        builder: (context, state) {
                          final hasFilter = state.mapOrNull(
                                loadedCategories: (s) =>
                                    s.currentPriceSort != null ||
                                    s.currentRatingSort != null ||
                                    s.currentIsNewest == true ||
                                    s.currentMinPrice != null ||
                                    s.currentMaxPrice != null,
                              ) ??
                              false;

                          return GestureDetector(
                            onTap: () async {
                              final currentState =
                                  context.read<ProductBloc>().state;

                              final result = await context.pushNamed(
                                'product-filter-page',
                                extra: {
                                  'priceSort': currentState.mapOrNull(
                                    loadedCategories: (s) => s.currentPriceSort,
                                  ),
                                  'ratingSort': currentState.mapOrNull(
                                    loadedCategories: (s) =>
                                        s.currentRatingSort,
                                  ),
                                  'isNewest': currentState.mapOrNull(
                                        loadedCategories: (s) =>
                                            s.currentIsNewest,
                                      ) ??
                                      false,
                                  'minPrice': currentState.mapOrNull(
                                    loadedCategories: (s) => s.currentMinPrice,
                                  ),
                                  'maxPrice': currentState.mapOrNull(
                                    loadedCategories: (s) => s.currentMaxPrice,
                                  ),
                                },
                              );

                              if (result != null &&
                                  result is Map<String, dynamic>) {
                                if (context.mounted) {
                                  final categoryId =
                                      currentState.currentCategoryId;

                                  context.read<ProductBloc>().add(
                                        ProductEvent.getAllProductsWithFilter(
                                          categoryId: categoryId,
                                          priceSort: result['priceSort'],
                                          ratingSort: result['ratingSort'],
                                          isNewest: result['isNewest'] ?? false,
                                          minPrice: result['minPrice'],
                                          maxPrice: result['maxPrice'],
                                        ),
                                      );
                                }
                              }
                            },
                            child: Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                color: hasFilter
                                    ? AppColor.primaryColor
                                    : AppColor.whiteColor,
                                borderRadius: BorderRadius.circular(12),
                                border: hasFilter
                                    ? null
                                    : Border.all(
                                        color: AppColor.primaryColor,
                                        width: 1.5,
                                      ),
                              ),
                              child: Center(
                                child: Image.asset(
                                  AppString.filterWhiteIcon,
                                  width: 20,
                                  height: 20,
                                  color: hasFilter
                                      ? AppColor.whiteColor
                                      : AppColor.primaryColor,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Stack(
                    children: [
                      Builder(builder: (context) {
                        // if (products.isEmpty) {
                        //   return const Center(
                        //     child: Text(
                        //       "Không có sản phẩm",
                        //       style: TextStyle(color: Colors.grey),
                        //     ),
                        //   );
                        // }

                        return GridView.builder(
                          controller: _productScrollController,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.56,
                          ),
                          itemCount:
                              products.length + (state.isLoadingMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= products.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(
                                    color: AppColor.primaryColor,
                                  ),
                                ),
                              );
                            }
                            final product = products[index];

                            int displayPrice = product.price;
                            if (product.variants != null &&
                                product.variants!.isNotEmpty) {
                              final variantPrices = product.variants!
                                  .where((v) => v.price != null)
                                  .map((v) => v.price!)
                                  .toList();
                              if (variantPrices.isNotEmpty) {
                                displayPrice = variantPrices
                                    .reduce((a, b) => a < b ? a : b);
                              }
                            }

                            return ProductCard(
                              name: product.name,
                              imageUrl: product.imageUrl ?? '',
                              price: displayPrice,
                              rating: 5,
                              sold: product.totalSold ?? 0,
                              discount: product.discount ?? 0,
                              onTap: () {
                                context.pushNamed("product-detail-page",
                                    pathParameters: {
                                      "id": product.id.toString()
                                    });
                              },
                            );
                          },
                        );
                      }),
                      BlocBuilder<ProductBloc, ProductState>(
                          buildWhen: (previous, current) =>
                              current is Loading || previous is Loading,
                          builder: (context, state) {
                            if (state is Loading) {
                              return CustomScrollView(
                                slivers: [
                                  SliverPadding(
                                    padding: const EdgeInsets.all(16),
                                    sliver: SliverGrid(
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 12,
                                        crossAxisSpacing: 12,
                                        childAspectRatio: 0.56,
                                      ),
                                      delegate: SliverChildBuilderDelegate(
                                        (context, index) =>
                                            const ProductCardShimmer(),
                                        childCount: 8,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
