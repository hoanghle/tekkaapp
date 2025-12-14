import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import '../../../widgets/cart/bottom_checkout_bar.dart';
import '../../../widgets/cart/cart_item_card.dart';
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
        create: (_) =>
            CartBloc()..add(CartEvent.getCart(userId: widget.userId)),
        child: BlocListener<CartBloc, CartState>(
          listener: (context, state) {
            if (state is CartError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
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
                              const Center(child: CircularProgressIndicator(
                                color: AppColor.primaryColor,
                              )),
                          loading: () =>
                              const Center(child: CircularProgressIndicator(
                                color: AppColor.primaryColor,
                              )),
                          error: (msg) => Center(child: Text(msg)),
                          loaded: (items, selectedIds) {
                            if (items.isEmpty) {
                              return const Center(
                                  child: Text('Giỏ hàng trống'));
                            }
                            return Column(
                              children: [
                                const SizedBox(height: 60),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: items.length,
                                    itemBuilder: (context, i) {
                                      final item = items[i];
                                      return _buildCartItem(
                                          context, item, selectedIds);
                                    },
                                  ),
                                ),
                                BottomCheckoutBar(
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
                      onBack: () => Navigator.pop(context, true),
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
        ));
  }

  Widget _buildCartItem(
      BuildContext context, CartItem item, Set<int> selectedIds) {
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
                        message:
                            'Bạn có chắc muốn xoá sản phẩm này khỏi giỏ hàng không?',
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
        child: CartItemCard(
          item: item,
          isSelected: selectedIds.contains(item.id),
          onToggleSelected: () {
            context.read<CartBloc>().add(CartEvent.toggleSelect(item.id));
          },
          isEditing: isEditing,
        ),
      ),
    );
  }
}
