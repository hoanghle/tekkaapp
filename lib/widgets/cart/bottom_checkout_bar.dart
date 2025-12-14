import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/cart/cart_item_model.dart';
import 'package:tekka_flutter_project/features/main/cart/bloc/cart_bloc.dart';
import 'cart_item_card.dart';
import 'confirm_dialog.dart';

class BottomCheckoutBar extends StatelessWidget {
  final List<CartItem> items;
  final Set<int> selectedIds;
  final bool isEditing;

  const BottomCheckoutBar({
    super.key,
    required this.items,
    required this.selectedIds,
    this.isEditing = false,
  });

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat('#,##0', 'vi_VN');
    final allSelected =
        items.isNotEmpty && items.every((i) => selectedIds.contains(i.id));

    double totalOriginal = 0;
    double totalAfterDiscount = 0;

    for (var i in items) {
      if (selectedIds.contains(i.id)) {
        final discount = i.product?.discount ?? 0;
        final priceAfterDiscount = i.price - i.price * (discount / 100);
        totalOriginal += i.price * i.quantity;
        totalAfterDiscount += priceAfterDiscount * i.quantity;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12)),
      ),
      child: Row(
        children: [
          MyTickBox(
            value: allSelected,
            onTap: () {
              context.read<CartBloc>().add(
                    CartEvent.toggleSelectAll(select: !allSelected),
                  );
            },
          ),
          const SizedBox(width: 8),
          const Text("Tất cả"),
          const Spacer(),
          if (!isEditing) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (totalOriginal != 0)
                  Text(
                    "${formatCurrency.format(totalOriginal)} đ",
                    style: AppTextStyle.contentStyle.copyWith(
                      fontSize: 13,
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: AppColor.greyIconColor,
                    ),
                  ),
                Text(
                  "${formatCurrency.format(totalAfterDiscount)} đ",
                  style: AppTextStyle.lableStyle.copyWith(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: totalAfterDiscount > 0
                  ? () {
                      // Get selected items
                      final selectedItems = items
                          .where((item) => selectedIds.contains(item.id))
                          .toList();
                      context.pushNamed('checkout-page', extra: selectedItems);
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Thanh toán (${selectedIds.length})",
                style: AppTextStyle.montStyle.copyWith(
                  color: AppColor.whiteColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ] else ...[
            ElevatedButton(
              onPressed: selectedIds.isNotEmpty
                  ? () async {
                      final confirm = await showConfirmDialog(
                        context: context,
                        message:
                            'Bạn có chắc muốn xoá ${selectedIds.length} sản phẩm đã chọn không?',
                      );
                      if (confirm) {
                        for (var id in selectedIds) {
                          context.read<CartBloc>().add(
                                CartEvent.removeItem(cartItemId: id),
                              );
                        }
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                "Xoá (${selectedIds.length})",
                style: AppTextStyle.montStyle.copyWith(
                  color: AppColor.whiteColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
