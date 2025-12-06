import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/cart/cart_item_model.dart';
import 'package:tekka_flutter_project/features/main/cart/bloc/cart_bloc.dart';
import 'confirm_dialog.dart';

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final bool isSelected;
  final VoidCallback onToggleSelected;
  final bool isEditing;
  final VoidCallback? onTap;
  
  const CartItemCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onToggleSelected,
    this.isEditing = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final discount = item.product?.discount ?? 0;
    final priceAfterDiscount = item.price - item.price * (discount / 100);
    final formatCurrency = NumberFormat('#,##0', 'vi_VN');

    return Padding(
      padding: AppPadding.pageHorizontalPadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MyTickBox(
            value: isSelected,
            onTap: onToggleSelected,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              onTap: isEditing ? null : () {
                context.pushNamed(
                  'product-detail-page',
                  pathParameters: {'id': item.productId.toString()},
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 4),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildProductImage(),
                    const SizedBox(width: 12),
                    Expanded(child: _buildProductInfo(context, formatCurrency, priceAfterDiscount)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage() {
    final imageUrl = item.variant?.imageUrl ?? item.product?.imageUrl ?? '';
    
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColor.greyBorderColor, width: 0.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7.5),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: Colors.grey.shade200,
            child: const Icon(Icons.image_not_supported),
          ),
        ),
      ),
    );
  }

  Widget _buildProductInfo(
      BuildContext context, NumberFormat formatCurrency, double priceAfterDiscount) {
    return SizedBox(
      height: 102,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.product?.name ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.contentStyle.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 3),
          Text(
            item.variant?.options != null && item.variant!.options!.isNotEmpty
                ? item.variant!.options!.map((o) => o.value).join(' / ')
                : '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle.contentStyle.copyWith(
              fontSize: 13,
              color: AppColor.blackColor.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "${formatCurrency.format(item.price)} đ",
            style: AppTextStyle.contentStyle.copyWith(
              fontSize: 13,
              decoration: TextDecoration.lineThrough,
              decorationColor: AppColor.greyIconColor,
              color: AppColor.greyIconColor,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${formatCurrency.format(priceAfterDiscount)} đ",
                style: AppTextStyle.contentStyle.copyWith(fontSize: 15),
              ),
              _buildQuantityButtons(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButtons(BuildContext context) {
    final maxAmount = item.variant?.amount ?? item.product?.amount ?? 999;
    
    return Row(
      children: [
        SizedBox(
          width: 26,
          height: 26,
          child: IconButton(
            icon: const Icon(Icons.remove, size: 20),
            padding: EdgeInsets.zero,
            onPressed: () async {
              if (item.quantity > 1) {
                context.read<CartBloc>().add(
                  CartEvent.updateQuantity(
                    cartItemId: item.id,
                    quantity: item.quantity - 1,
                  ),
                );
              } else {
                final confirm = await showConfirmDialog(
                  context: context,
                  message: 'Bạn có chắc muốn xoá sản phẩm này khỏi giỏ hàng không?',
                );
                if (confirm) {
                  context.read<CartBloc>().add(
                    CartEvent.removeItem(cartItemId: item.id),
                  );
                }
              }
            },
          ),
        ),
        Text(
          item.quantity.toString(),
          style: AppTextStyle.contentStyle.copyWith(
            fontSize: 15,
            color: AppColor.blackColor,
          ),
        ),
        SizedBox(
          width: 28,
          height: 28,
          child: IconButton(
            icon: Icon(
              Icons.add, 
              size: 20,
              color: item.quantity >= maxAmount 
                ? AppColor.greyIconColor.withOpacity(0.5)
                : null,
            ),
            padding: EdgeInsets.zero,
            onPressed: () {
              if (item.quantity >= maxAmount) {
                showInfoDialog(
                  context: context,
                  message: 'Đã đạt số lượng tối đa của sản phẩm trong kho :(',
                  buttonColor: AppColor.primaryColor,
                );
              } else {
                context.read<CartBloc>().add(
                  CartEvent.updateQuantity(
                    cartItemId: item.id,
                    quantity: item.quantity + 1,
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }
}

class MyTickBox extends StatelessWidget {
  final bool value;
  final VoidCallback onTap;
  final double size;

  const MyTickBox({
    super.key,
    required this.value,
    required this.onTap,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: value ? AppColor.primaryColor : Colors.blue,
            width: 2,
          ),
          color: value ? AppColor.primaryColor : Colors.transparent,
        ),
        child: value
            ? const Icon(Icons.check, color: Colors.white, size: 16)
            : null,
      ),
    );
  }
}
