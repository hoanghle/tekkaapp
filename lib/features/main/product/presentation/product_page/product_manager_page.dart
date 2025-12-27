import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/numbers.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/features/main/product/bloc/product_management/product_management_bloc.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';
import 'package:tekka_flutter_project/widgets/my_tab_item.dart';

import '../../../../../core/constants/ui_values.dart';
import '../../../../../models/product/product_model.dart';
import '../../../../../widgets/my_app_bar.dart';
import '../../../../../widgets/my_search_button.dart';

class ProductManagerPage extends StatefulWidget {
  const ProductManagerPage({super.key});

  @override
  State<ProductManagerPage> createState() => _ProductManagerPageState();
}

class _ProductManagerPageState extends State<ProductManagerPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    context
        .read<ProductManagementBloc>()
        .add(const ProductManagementEvent.started());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filterProducts(List<Product> products, String query) {
    if (query.isEmpty) return products;
    return products
        .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: MyAppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () => context.push('/product-flow/create'),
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
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: AppPadding.pageHorizontalPadding,
            child: Text("Quản lý sản phẩm".toUpperCase(),
                style: AppTextStyle.headerStyle),
          ),
          const SizedBox(height: 20),
          BlocBuilder<ProductManagementBloc, ProductManagementState>(
            builder: (context, state) {
              return Padding(
                padding: AppPadding.pageHorizontalPadding,
                child: SizedBox(
                  height: 45,
                  child: _buildTabs(
                    context,
                    state,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Padding(
            padding: AppPadding.pageHorizontalPadding,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, child) {
                return MySearchField(
                  hintText: 'Tìm kiếm sản phẩm...',
                  controller: _searchController,
                  onChanged: (query) {
                    context
                        .read<ProductManagementBloc>()
                        .add(ProductManagementEvent.searchProduct(query));
                  },
                );
              },
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              children: [
                _buildProductSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ValueListenableBuilder<TextEditingValue> _buildProductSection() {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _searchController,
      builder: (context, value, child) {
        final searchQuery = value.text;

        return BlocConsumer<ProductManagementBloc, ProductManagementState>(
          listener: (context, state) {
            if (state is Error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage),
                  backgroundColor: Colors.red,
                ),
              );
            }
            if (state is Loaded && state.message.isNotEmpty) {
              showDialog(
                context: context,
                builder: (context) {
                  return Dialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      side: const BorderSide(
                        color: AppColor.primaryColor,
                        width: 1.0,
                      ),
                    ),
                    insetPadding: AppPadding.pageHorizontalPadding,
                    child: Container(
                      padding: AppPadding.pageHorizontalPadding,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.0),
                        color: Colors.white,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 20.0),
                          Center(
                            child: Text(
                              "THÔNG BÁO",
                              style: AppTextStyle.contentStyle.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColor.primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20.0),
                          Text(
                            state.message,
                            style: AppTextStyle.contentStyle,
                          ),
                          const SizedBox(height: 24.0),
                          MyButton(
                            label: 'OK',
                            onTap: () {
                              Navigator.of(context).pop();
                            },
                          ),
                          const SizedBox(height: 16.0),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
          },
          builder: (context, state) {
            if (state is Loaded) {
              if (state.isLoading) {
                return const Center(
                    child: CircularProgressIndicator(
                  color: AppColor.primaryColor,
                ));
              }

              final products = state.selectedTabIndex == 0
                  ? state.activeProducts
                  : state.deactiveProducts;
              final filteredProducts = _filterProducts(products, searchQuery);

              if (filteredProducts.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        searchQuery.isEmpty
                            ? "Chưa có sản phẩm nào"
                            : "Không tìm thấy sản phẩm",
                        style: AppTextStyle.montStyle.copyWith(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context
                      .read<ProductManagementBloc>()
                      .add(ProductManagementEvent.getProducts(
                        isActive: state.selectedTabIndex == 0 ? 1 : 0,
                        limit: AppNumber.limitLoad,
                      ));
                },
                child: ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filteredProducts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    return _ProductManagementCard(product: product);
                  },
                ),
              );
            }
            return const Center(
                child: CircularProgressIndicator(
              color: AppColor.primaryColor,
            ));
          },
        );
      },
    );
  }

  Widget _buildTabs(BuildContext context, ProductManagementState state) {
    return ListView.builder(
      controller: _scrollController,
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      itemCount: 2,
      itemBuilder: (context, index) {
        return MyTabItem(
          text: [
            "Đang bán",
            "Vô hiệu hóa",
          ][index],
          isChosen: state.selectedTabIndex == index,
          itemCount: 2,
          onTap: () {
            context.read<ProductManagementBloc>().add(
                  ProductManagementEvent.changeTab(
                    index,
                    _searchController.text,
                  ),
                );
          },
        );
      },
    );
  }
}

class _ProductManagementCard extends StatelessWidget {
  final Product product;

  const _ProductManagementCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.greyBorderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: product.imageUrl != null &&
                          product.imageUrl!.isNotEmpty
                      ? Image.network(
                          product.imageUrl!,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 80,
                            height: 80,
                            color: AppColor.secondaryColor,
                            child: const Icon(Icons.image_not_supported,
                                color: Colors.grey),
                          ),
                        )
                      : Container(
                          width: 80,
                          height: 80,
                          color: AppColor.secondaryColor,
                          child: const Icon(Icons.image, color: Colors.grey),
                        ),
                ),
                if (product.isActive == 0) ...[
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.lock,
                          color: AppColor.whiteColor,
                          size: 32,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 2, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "Vô hiệu hóa",
                            style: AppTextStyle.montStyle.copyWith(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColor.blackColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "${product.price.toString().replaceAllMapped(
                          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                          (Match m) => '${m[1]}.',
                        )}đ",
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColor.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        "Kho: ${product.amount}",
                        style: AppTextStyle.montStyle.copyWith(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.shopping_cart_outlined,
                          size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        "Đã bán: ${product.totalSold}",
                        style: AppTextStyle.montStyle.copyWith(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  if (product.variants != null &&
                      product.variants!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      "${product.variants!.length} phân loại",
                      style: AppTextStyle.montStyle.copyWith(
                        fontSize: 12,
                        color: AppColor.primaryColor,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              children: [
                MyIconButton(
                  iconUrl: AppString.pencilIcon,
                  size: 24,
                  onTap: () {
                    context.pushNamed(
                      'edit-product-page',
                      pathParameters: {'id': product.id.toString()},
                    );
                  },
                ),
                const SizedBox(height: 33),
                MyIconButton(
                  iconUrl: AppString.alertIcon,
                  size: 24,
                  onTap: () {
                    _showDeleteConfirmation(context, product);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
          side: const BorderSide(
            color: AppColor.primaryColor,
            width: 1.0,
          ),
        ),
        insetPadding: AppPadding.pageHorizontalPadding,
        child: Container(
          padding: AppPadding.pageHorizontalPadding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text(
                product.isActive == 1
                    ? "Vô hiệu hóa".toUpperCase()
                    : "Mở khóa".toUpperCase(),
                style: AppTextStyle.headerStyle,
              ),
              const SizedBox(height: 16),
              product.isActive == 1
                  ? Text(
                      "Bạn có chắc muốn vô hiệu hóa sản phẩm ${product.name.toUpperCase()}?",
                      style: AppTextStyle.contentStyle,
                    )
                  : Text(
                      "Bạn có chắc muốn mở khóa sản phẩm ${product.name.toUpperCase()}?",
                      style: AppTextStyle.contentStyle,
                    ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: MyButton(
                      label: "Hủy",
                      buttonColor: AppColor.alertColor,
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: 24.0),
                  Expanded(
                    child: MyButton(
                      label: "Xác nhận",
                      onTap: () {
                        if (product.isActive == 1) {
                          context.read<ProductManagementBloc>().add(
                                ProductManagementEvent.deactivateProduct(
                                    product.id),
                              );
                        } else {
                          context.read<ProductManagementBloc>().add(
                                ProductManagementEvent.activateProduct(
                                    product.id),
                              );
                        }
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
            ],
          ),
        ),
      ),
    );
  }
}
