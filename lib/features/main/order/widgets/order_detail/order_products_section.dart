import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class OrderProductsSection extends StatefulWidget {
  final List<dynamic> items;
  final int orderId;
  final String orderStatus;

  const OrderProductsSection({
    super.key,
    required this.items,
    required this.orderId,
    required this.orderStatus,
  });

  @override
  State<OrderProductsSection> createState() => _OrderProductsSectionState();
}

class _OrderProductsSectionState extends State<OrderProductsSection> {
  NumberFormat get _currencyFormat => NumberFormat('#,###', 'vi_VN');

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'THÔNG TIN SẢN PHẨM',
          style: AppTextStyle.headerStyle.copyWith(
            color: AppColor.blackColor,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 12),
        ...widget.items.map((item) => _buildProductItem(context, item)),
      ],
    );
  }

  Widget _buildProductItem(BuildContext context, dynamic item) {
    final product = item.product;
    final variant = item.variant;

    final String variantText = (variant != null && variant.options != null)
        ? variant.options.map((o) => o.value).join(', ')
        : '';

    final discount = product?.discount ?? 0;
    final price = item.price;
    final priceBeforeDiscount =
        discount > 0 ? (price / (1 - discount / 100)).round() : price;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => context.pushNamed('product-detail-page',
            pathParameters: {"id": product.id.toString()}),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColor.greyBorderColor),
                    image: () {
                      final imageUrl = variant?.imageUrl ?? product?.imageUrl;
                      return imageUrl != null
                          ? DecorationImage(
                              image: NetworkImage(imageUrl),
                              fit: BoxFit.cover,
                            )
                          : null;
                    }(),
                  ),
                  child: () {
                    final imageUrl = variant?.imageUrl ?? product?.imageUrl;
                    return imageUrl == null
                        ? const Icon(Icons.image, color: AppColor.greyIconColor)
                        : null;
                  }(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 80,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              product?.name ?? '',
                              style: AppTextStyle.contentStyle.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              variantText.isNotEmpty
                                  ? 'Phân loại: $variantText'
                                  : '',
                              style: AppTextStyle.contentStyle.copyWith(
                                fontSize: AppValue.smallFontSize,
                                color: AppColor.greyIconColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'x${item.amount}',
                                  style: AppTextStyle.contentStyle.copyWith(
                                    fontSize: AppValue.smallFontSize,
                                    color: AppColor.greyIconColor,
                                  ),
                                ),
                                Row(
                                  children: [
                                    if (discount > 0) ...[
                                      Text(
                                        '${_currencyFormat.format(priceBeforeDiscount)}đ',
                                        style: AppTextStyle.contentStyle.copyWith(
                                          fontSize: AppValue.smallFontSize,
                                          color: AppColor.greyIconColor,
                                          decoration: TextDecoration.lineThrough,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Text(
                                      '${_currencyFormat.format(price)}đ',
                                      style: AppTextStyle.contentStyle.copyWith(
                                        fontSize: AppValue.defaultFontSize,
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
