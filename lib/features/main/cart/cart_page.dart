import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import '../../../widgets/cart/confirm_dialog.dart';
import '../../../widgets/header_action_buttons.dart';
import '../../../models/cart/cart_item_model.dart';
import 'bloc/cart_bloc.dart';

class CartPage extends StatefulWidget {
  final int userId;
  const CartPage({super.key, required this.userId});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  bool isEditing = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CartBloc()..add(CartEvent.getCart(userId: widget.userId)),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        body: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 60),
                child: BlocBuilder<CartBloc, CartState>(
                  builder: (context, state) {
                    return state.when(
                      initial: () =>
                      const Center(child: CircularProgressIndicator()),
                      loading: () =>
                      const Center(child: CircularProgressIndicator()),
                      error: (msg) => Center(child: Text(msg)),
                      loaded: (items, selectedIds) {
                        if (items.isEmpty) {
                          return const Center(child: Text('Giỏ hàng trống'));
                        }
                        return Column(
                          children: [
                            const SizedBox(height: 25),
                            Expanded(
                              child: ListView.builder(
                                itemCount: items.length,
                                itemBuilder: (context, i) {
                                  final item = items[i];
                                  return _buildCartItem(context, item, selectedIds);
                                },
                              ),
                            ),
                            _BottomCheckoutBar(
                              items: items,
                              selectedIds: selectedIds,
                              isEditing: isEditing,
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 6,
                left: 12,
                right: 12,
                child: HeaderActionButtons(
                  onBack: () => Navigator.pop(context),
                  showCart: false,
                  showNotification: false,
                  showEditCart: true,
                  editText: isEditing ? 'Xong' : 'Sửa',
                  onEditCart: () {
                    setState(() => isEditing = !isEditing);
                  },
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 10,
                left: 0,
                right: 0,
                child: Center(
                  child: BlocBuilder<CartBloc, CartState>(
                    builder: (context, state) {
                      String title = 'Giỏ hàng';
                      state.maybeWhen(
                        loaded: (items, _) {
                          if (items.isNotEmpty) {
                            title = 'Giỏ hàng (${items.length})';
                          }
                        },
                        orElse: () {},
                      );
                      return Text(
                        title,
                        style: AppTextStyle.montStyle.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartItem item, Set<int> selectedIds) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Slidable(
        key: ValueKey(item.id),
        endActionPane: isEditing
            ? null
            : ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) async {
                final confirm = await showConfirmDialog(
                  context: context,
                  message: 'Bạn có chắc muốn xoá sản phẩm này khỏi giỏ hàng không?',
                );
                if (confirm) {
                  context.read<CartBloc>().add(
                    CartEvent.removeItem(cartItemId: item.id),
                  );
                }
              },
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Xoá',
              borderRadius: BorderRadius.circular(8),
            ),
          ],
        ),
        child: _CartItemCard(
          item: item,
          isSelected: selectedIds.contains(item.id),
          onToggleSelected: () {
            context.read<CartBloc>().add(CartEvent.toggleSelect(item.id));
          },
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final bool isSelected;
  final VoidCallback onToggleSelected;
  final VoidCallback? onTap;

  const _CartItemCard({
    required this.item,
    required this.isSelected,
    required this.onToggleSelected,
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
              child: Container(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 4)
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColor.greyBorderColor,
                          width: 0.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7.5),
                        child: Image.network(
                          item.product?.imageUrl ?? '',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 102,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product?.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.contentStyle.copyWith(
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.variant?.options != null &&
                                      item.variant!.options!.isNotEmpty
                                  ? item.variant!.options!
                                      .map((o) => o.value)
                                      .join(' / ')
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
                                  style: AppTextStyle.contentStyle
                                      .copyWith(fontSize: 15),
                                ),
                                Row(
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
                                    Text(item.quantity.toString(),
                                        style:
                                            AppTextStyle.contentStyle.copyWith(
                                          fontSize: 15,
                                          color: AppColor.blackColor,
                                        )),
                                    SizedBox(
                                      width: 28,
                                      height: 28,
                                      child: IconButton(
                                        icon: const Icon(Icons.add, size: 20),
                                        padding: EdgeInsets.zero,
                                        onPressed: () {
                                          context.read<CartBloc>().add(
                                            CartEvent.updateQuantity(
                                              cartItemId: item.id,
                                              quantity: item.quantity + 1,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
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
        ));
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

class _BottomCheckoutBar extends StatelessWidget {
  final List<CartItem> items;
  final Set<int> selectedIds;
  final bool isEditing;

  const _BottomCheckoutBar({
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
                  style: AppTextStyle.lableStyle.copyWith(
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: totalAfterDiscount > 0 ? () {} : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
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
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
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
