import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/ui_values.dart';
import '../../../models/category/category_model.dart';
import '../../../widgets/my_search_button.dart';
import '../../../widgets/product_card.dart';
import 'bloc/category_bloc.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _categoryScrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    context
        .read<CategoryBloc>()
        .add(const CategoryEvent.getAllCategoriesAndProducts());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _categoryScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      body: BlocBuilder<CategoryBloc, CategoryState>(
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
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
                          context.goNamed('create-category-page');
                        } else if (value == 'product') {
                          context.go('/product-flow/create');
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'category',
                          child: Text('Thêm danh mục'),
                        ),
                        PopupMenuItem(
                          value: 'product',
                          child: Text('Thêm sản phẩm'),
                        ),
                      ],
                      icon: const Icon(
                        Icons.add_outlined,
                        color: AppColor.primaryColor,
                        size: 34,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppColor.primaryColor,
                        size: 34,
                      ),
                      onPressed: () {
                        context.goNamed('product-manager-page'); // hoặc 'category-manager-page'
                      },
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: AppPadding.pageHorizontalPadding,
                  child: Text(
                    "Danh mục sản phẩm".toUpperCase(),
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColor.blackColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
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

                      return Builder(
                        builder: (buttonContext) {
                          return GestureDetector(
                            onTap: () {
                              if (category.id == -1) {
                                context
                                    .read<CategoryBloc>()
                                    .add(const CategoryEvent.getAllProducts());
                              } else {
                                context.read<CategoryBloc>().add(
                                    CategoryEvent.getProductsByCategory(
                                        category.id));
                              }
                            },
                            onLongPress: () async {
                              if (category.id == -1) return;

                              final subList = subCategories
                                  .where((c) => c.parentId == category.id)
                                  .toList();

                              if (subList.isEmpty) return;

                              final RenderBox button =
                                  buttonContext.findRenderObject() as RenderBox;
                              final RenderBox overlay =
                                  Overlay.of(buttonContext)
                                      .context
                                      .findRenderObject() as RenderBox;

                              final RelativeRect position =
                                  RelativeRect.fromRect(
                                Rect.fromPoints(
                                  button.localToGlobal(
                                      Offset(30, button.size.height + 6),
                                      ancestor: overlay),
                                  button.localToGlobal(
                                      button.size.bottomRight(
                                          Offset(30, button.size.height + 6)),
                                      ancestor: overlay),
                                ),
                                Offset.zero & overlay.size,
                              );

                              final selectedChild = await showMenu<Category>(
                                context: buttonContext,
                                position: position,
                                color: AppColor.whiteColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: const BorderSide(
                                      color: AppColor.primaryColor, width: 0.8),
                                ),
                                items: subList.map((sub) {
                                  return PopupMenuItem<Category>(
                                    value: sub,
                                    child: Text(
                                      sub.name,
                                      style: AppTextStyle.montStyle
                                          .copyWith(color: AppColor.blackColor),
                                    ),
                                  );
                                }).toList(),
                              );

                              if (selectedChild != null && context.mounted) {
                                context.read<CategoryBloc>().add(
                                    CategoryEvent.getProductsByCategory(
                                        selectedChild.id));

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        "Đang xem danh mục con: ${selectedChild.name}"),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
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
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: AppPadding.pageHorizontalPadding,
                  child: MySearchField(
                    hintText: 'Tìm kiếm sản phẩm...',
                    controller: _searchController,
                    onChanged: (query) {
                      if (_debounce?.isActive ?? false) _debounce!.cancel();

                      _debounce = Timer(const Duration(milliseconds: 500), () {
                        final bloc = context.read<CategoryBloc>();
                        final currentState = bloc.state;
                        final currentSelectedChildId =
                            currentState.selectedChildId;
                        final currentSelectedParentId =
                            currentState.selectedParentId;

                        if (query.trim().isEmpty) {
                          final currentCategoryId =
                              currentSelectedChildId ?? currentSelectedParentId;
                          if (currentCategoryId != null) {
                            bloc.add(
                              CategoryEvent.getProductsByCategory(
                                  currentCategoryId),
                            );
                          } else {
                            bloc.add(
                              const CategoryEvent.getAllProducts(),
                            );
                          }
                        } else {
                          bloc.add(
                            CategoryEvent.searchProducts(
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
                const SizedBox(height: 10),
                Expanded(
                  child: Stack(
                    children: [
                      Builder(builder: (context) {
                        if (products.isEmpty) {
                          return const Center(
                            child: Text(
                              "Không có sản phẩm",
                              style: TextStyle(color: Colors.grey),
                            ),
                          );
                        }

                        return GridView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.56,
                          ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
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
                      BlocBuilder<CategoryBloc, CategoryState>(
                        buildWhen: (previous, current) =>
                            current is Loading || previous is Loading,
                        builder: (context, state) {
                          if (state is Loading) {
                            return Container(
                              color: Colors.black12,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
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
