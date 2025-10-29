import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/ui_values.dart';
import '../../../../models/product/product_model.dart';
import '../../../../widgets/my_back_header.dart';
import '../../../../widgets/my_search_button.dart';
import '../bloc/category_bloc.dart';

class ProductManagerPage extends StatefulWidget {
  const ProductManagerPage({super.key});

  @override
  State<ProductManagerPage> createState() => _ProductManagerPageState();
}

class _ProductManagerPageState extends State<ProductManagerPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(const CategoryEvent.getAllProducts());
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
      body: Column(
        children: [
          const SizedBox(height: 20.0),
          const Align(
            alignment: Alignment.centerLeft,
            child: MyBackHeader(),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: AppPadding.pageHorizontalPadding,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Quản lý sản phẩm".toUpperCase(),
                style: AppTextStyle.montStyle.copyWith(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColor.blackColor,
                ),
              ),
            ),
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
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, child) {
                final searchQuery = value.text;
                
                return BlocConsumer<CategoryBloc, CategoryState>(
                  listener: (context, state) {
                    state.maybeWhen(
                      orElse: () {},
                      success: (message, tempProductInfo, products) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(message),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      error: (message, tempProductInfo) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(message),
                            backgroundColor: Colors.red,
                          ),
                        );
                      },
                    );
                  },
                  builder: (context, state) {
                    if (state is Loading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final products = state.products ?? [];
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
                            .read<CategoryBloc>()
                            .add(const CategoryEvent.getAllProducts());
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: filteredProducts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          return _ProductManagementCard(product: product);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: product.imageUrl != null && product.imageUrl!.isNotEmpty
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
                IconButton(
                  onPressed: () {
                    context.pushNamed(
                      'edit-product-page',
                      pathParameters: {'id': product.id.toString()},
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  color: AppColor.primaryColor,
                  iconSize: 24,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(height: 8),
                IconButton(
                  onPressed: () {
                    _showDeleteConfirmation(context, product);
                  },
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.red,
                  iconSize: 24,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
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
      builder: (dialogContext) => AlertDialog(
        title: Text(
          "Xác nhận xóa",
          style: AppTextStyle.montStyle.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          "Bạn có chắc chắn muốn xóa sản phẩm \"${product.name}\"?",
          style: AppTextStyle.montStyle,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              "Hủy",
              style: AppTextStyle.montStyle.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<CategoryBloc>().add(
                CategoryEvent.deleteProduct(product.id),
              );
            },
            child: Text(
              "Xóa",
              style: AppTextStyle.montStyle.copyWith(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}