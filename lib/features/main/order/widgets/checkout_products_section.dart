import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/cart/cart_item_model.dart';

class CheckoutProductsSection extends StatefulWidget {
  final List<CartItem> selectedItems;

  const CheckoutProductsSection({
    super.key,
    required this.selectedItems,
  });

  @override
  State<CheckoutProductsSection> createState() =>
      _CheckoutProductsSectionState();
}

class _CheckoutProductsSectionState extends State<CheckoutProductsSection> {
  bool _isExpanded = false;
  final NumberFormat _currencyFormat = NumberFormat('#,###', 'vi_VN');

  @override
  Widget build(BuildContext context) {
    final displayItems = _isExpanded || widget.selectedItems.length <= 2
        ? widget.selectedItems
        : widget.selectedItems.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'THÔNG TIN VẬT PHẨM',
          style: AppTextStyle.headerStyle.copyWith(
            color: AppColor.blackColor,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(AppValue.defaultSpacing),
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: AppBoxDecoration.cardBorderRadius,
            border: Border.all(color: AppColor.primaryColor, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displayItems.length,
                separatorBuilder: (_, __) => Container(
                  margin: const EdgeInsets.symmetric(vertical: AppValue.defaultSpacing),
                  height: 1,
                  color: AppColor.greyBorderColor,
                ),
                itemBuilder: (context, index) {
                  final item = displayItems[index];
                  return _buildProductItem(item);
                },
              ),
              if (widget.selectedItems.length > 2) ...[
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isExpanded
                              ? 'Thu gọn'
                              : 'Xem thêm (${widget.selectedItems.length - 2} sản phẩm)',
                          style: AppTextStyle.contentStyle.copyWith(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        SvgPicture.asset(
                          _isExpanded
                              ? AppString.arrowUpSvg
                              : AppString.arrowDownSvg,
                          colorFilter: const ColorFilter.mode(
                            AppColor.primaryColor,
                            BlendMode.srcIn,
                          ),
                          height: 24,
                          width: 24,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildProductItem(CartItem item) {
    final discount = item.product?.discount ?? 0;
    final priceAfterDiscount = item.price - item.price * (discount / 100);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: AppColor.greyD9Color,
          ),
          child: Builder(
            builder: (context) {
              final imageUrl = item.variant?.imageUrl ?? item.product?.imageUrl ?? '';
              
              return imageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.image,
                              color: AppColor.greyIconColor);
                        },
                      ),
                    )
                  : const Icon(Icons.image, color: AppColor.greyIconColor);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 80,
            child:
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.product?.name ?? '',
                  style: AppTextStyle.contentStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.variant != null && item.variant!.options != null) ...[
                  Text(
                    'Phân loại: ${item.variant!.options!.map((opt) => opt.value).join(', ')}',
                    style: AppTextStyle.contentStyle.copyWith(
                      fontSize: AppValue.smallFontSize,
                      color: AppColor.greyIconColor,
                    ),
                  ),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'x${item.quantity}',
                      style: AppTextStyle.contentStyle.copyWith(
                        fontSize: AppValue.smallFontSize,
                      ),
                    ),
                    Row(
                      children: [
                        if (discount > 0) ...[
                          Text(
                            '${_currencyFormat.format(item.price)}đ',
                            style: AppTextStyle.contentStyle.copyWith(
                              fontSize: AppValue.smallFontSize,
                              color: AppColor.greyIconColor,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          '${_currencyFormat.format(priceAfterDiscount)}đ',
                          style: AppTextStyle.contentStyle.copyWith(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

              ],
            ),
          )
        ),
      ],
    );
  }
}
