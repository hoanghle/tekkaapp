import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/person/logic/banner_management/banner_management_bloc.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';

class ProductSelectionDialog extends StatelessWidget {
  final Function(Product) onProductSelected;

  const ProductSelectionDialog({
    super.key,
    required this.onProductSelected,
  });

  @override
  Widget build(BuildContext context) {
    final bannerBloc = context.read<BannerManagementBloc>();
    bannerBloc.add(const BannerManagementEvent.getAllProducts());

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
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text(
                "Chọn sản phẩm".toUpperCase(),
                style: AppTextStyle.headerStyle,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<BannerManagementBloc, BannerManagementState>(
                  builder: (context, state) {
                    if (state is Loading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColor.primaryColor,
                        ),
                      );
                    }
                    
                    List<Product> products = [];
                    if (state is LoadedProducts) {
                      products = state.products;
                    } else {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColor.primaryColor,
                        ),
                      );
                    }
                    
                    if (products.isEmpty) {
                      return Center(
                        child: Text(
                          "Không tìm thấy sản phẩm",
                          style: AppTextStyle.contentStyle.copyWith(
                            color: AppColor.greyContentColor,
                          ),
                        ),
                      );
                    }
                    
                    return ListView.separated(
                      itemCount: products.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 0.7,
                        thickness: 1,
                        color: AppColor.greyBorderColor,
                        indent: 16,
                        endIndent: 16,
                      ),
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return InkWell(
                          onTap: () {
                            onProductSelected(product);
                            Navigator.of(context).pop();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                product.imageUrl != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.network(
                                          product.imageUrl!,
                                          width: 80,
                                          height: 80,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              width: 80,
                                              height: 80,
                                              decoration: BoxDecoration(
                                                color: Colors.grey[200],
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: const Icon(
                                                Icons.image_outlined,
                                                size: 32,
                                                color: AppColor.greyContentColor,
                                              ),
                                            );
                                          },
                                        ),
                                      )
                                    : Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[200],
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.image_outlined,
                                          size: 32,
                                          color: AppColor.greyContentColor,
                                        ),
                                      ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyle.contentStyle.copyWith(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${product.price.toString().replaceAllMapped(
                                          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                                          (Match m) => '${m[1]}.',
                                        )} đ',
                                        style: AppTextStyle.contentStyle.copyWith(
                                          color: AppColor.primaryColor,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Đóng'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
