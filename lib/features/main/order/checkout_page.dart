import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/features/main/order/bloc/checkout_bloc.dart'
    as checkout;
import 'package:tekka_flutter_project/features/main/order/bloc/order_bloc.dart'
    as order;
import 'package:tekka_flutter_project/features/main/order/widgets/checkout_address_section.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/checkout_note_section.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/checkout_products_section.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/payment.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/price.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/voucher.dart';
import 'package:tekka_flutter_project/models/address/user_address_model.dart';
import 'package:tekka_flutter_project/models/cart/cart_item_model.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';

class CheckoutPage extends StatefulWidget {
  final List<CartItem> selectedItems;

  const CheckoutPage({
    super.key,
    required this.selectedItems,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  NumberFormat get _currencyFormat => NumberFormat('#,###', 'vi_VN');

  double _calculateTotal() {
    double total = 0;
    for (var item in widget.selectedItems) {
      final discount = item.product?.discount ?? 0;
      final priceAfterDiscount = item.price - item.price * (discount / 100);
      total += priceAfterDiscount * item.quantity;
    }
    return total;
  }

  double _calculateDiscount(Voucher? voucher) {
    if (voucher == null) return 0;

    final total = _calculateTotal();
    if (total < voucher.minOrderValue) return 0;

    if (voucher.type == 'percent') {
      final discount = total * (voucher.value / 100);
      if (voucher.maxDiscount > 0 && discount > voucher.maxDiscount) {
        return voucher.maxDiscount.toDouble();
      }
      return discount;
    } else {
      return voucher.value;
    }
  }

  void _handleCheckout(
    BuildContext context,
    UserAddress? selectedAddress,
    Voucher? selectedVoucher,
    String paymentMethod,
  ) {
    if (selectedAddress == null || selectedAddress.id == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn địa chỉ giao hàng')),
      );
      return;
    }

    final user = SessionData.mine;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập')),
      );
      return;
    }

    final items = widget.selectedItems.map((item) {
      return {
        'cart_item_id': item.id,
        'product_id': item.productId,
        'variant_id': item.variantId,
        'quantity': item.quantity,
        'price': item.price,
      };
    }).toList();

    Map<String, dynamic>? voucherData;
    if (selectedVoucher != null) {
      final discountAmount = _calculateDiscount(selectedVoucher);
      voucherData = {
        'id': selectedVoucher.id,
        'discount_amount': discountAmount,
      };
    }

    final fullAddress =
        '${selectedAddress.receiverAddress}, ${selectedAddress.wardName}, ${selectedAddress.districtName}, ${selectedAddress.provinceName}';

    final note = _noteController.text.trim();
    final finalTotal = (_calculateTotal() - _calculateDiscount(selectedVoucher))
        .clamp(0.0, double.infinity);

    context.read<order.OrderBloc>().add(
          order.OrderEvent.createOrder(
            userId: user.id,
            userName: selectedAddress.receiverName,
            userPhone: selectedAddress.receiverPhone,
            userAddress: fullAddress,
            payment: paymentMethod,
            userNote: note.isEmpty ? null : note,
            items: items,
            voucher: voucherData,
            finalPrice: finalTotal,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => checkout.CheckoutBloc()
            ..add(checkout.CheckoutEvent.loadAddresses(
                userId: SessionData.mine?.id ?? 0)),
        ),
        BlocProvider(create: (context) => order.OrderBloc()),
      ],
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        appBar: const MyAppBar(),
        body: MultiBlocListener(
          listeners: [
            BlocListener<order.OrderBloc, order.OrderState>(
              listener: (context, state) {
                if (state is order.Created) {
                  // Get payment method from CheckoutBloc state since backend doesn't return it
                  final checkoutState =
                      context.read<checkout.CheckoutBloc>().state;
                  String paymentMethod = 'COD';
                  if (checkoutState is checkout.Loaded) {
                    paymentMethod = checkoutState.selectedPaymentMethod;
                  }

                  if (paymentMethod == "COD") {
                    context.goNamed('order-success-page');
                  } else if (paymentMethod == "VNPAY" &&
                      state.paymentUrl != null) {
                    final paymentUrl = state.paymentUrl;
                    context.pushNamed('vnp-payment-page', queryParameters: {
                      "paymentUrl": paymentUrl,
                    });
                  }
                } else if (state is order.Error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColor.alertColor,
                    ),
                  );
                }
              },
            ),
            BlocListener<checkout.CheckoutBloc, checkout.CheckoutState>(
              listener: (context, state) {
                if (state is checkout.Error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Không thể tải địa chỉ: ${state.message}'),
                      backgroundColor: AppColor.alertColor,
                    ),
                  );
                }
              },
            ),
          ],
          child: BlocBuilder<checkout.CheckoutBloc, checkout.CheckoutState>(
            builder: (context, checkoutState) {
              if (checkoutState is checkout.Initial ||
                  checkoutState is checkout.Loading) {
                return const Center(
                    child: CircularProgressIndicator(
                  color: AppColor.primaryColor,
                ));
              }

              if (checkoutState is checkout.Error) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 64, color: AppColor.alertColor),
                      const SizedBox(height: 16),
                      Text(checkoutState.message),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<checkout.CheckoutBloc>().add(
                                checkout.CheckoutEvent.loadAddresses(
                                    userId: SessionData.mine?.id ?? 0),
                              );
                        },
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                );
              }

              if (checkoutState is checkout.Loaded) {
                final addresses = checkoutState.addresses;
                final selectedAddress = checkoutState.selectedAddress;
                final selectedVoucher = checkoutState.selectedVoucher;
                final paymentMethod = checkoutState.selectedPaymentMethod;
                final deliveryMethod = checkoutState.selectedDeliveryMethod;
                final total = _calculateTotal();
                final discount = _calculateDiscount(selectedVoucher);
                final finalTotal =
                    (total - discount).clamp(0.0, double.infinity);

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: AppPadding.pageHorizontalPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'tạo đơn hàng'.toUpperCase(),
                              style: AppTextStyle.headerStyle,
                            ),
                            const SizedBox(height: 20),
                            CheckoutAddressSection(
                              addresses: addresses,
                              selectedAddress: selectedAddress,
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            CheckoutProductsSection(
                                selectedItems: widget.selectedItems),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            VoucherSection(
                              selectedVoucher: selectedVoucher,
                              orderTotal: total,
                              productIds: [
                                ...widget.selectedItems
                                    .map((item) => item.productId)
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            PaymentMethodSection(selectedMethod: paymentMethod),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            CheckoutNoteSection(
                                noteController: _noteController),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            PriceSection(
                              total: total,
                              discount: discount,
                              finalTotal: finalTotal,
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                    _buildBottomBar(
                      context,
                      selectedAddress,
                      selectedVoucher,
                      paymentMethod,
                    ),
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    UserAddress? selectedAddress,
    Voucher? selectedVoucher,
    String paymentMethod,
  ) {
    return BlocBuilder<order.OrderBloc, order.OrderState>(
      builder: (context, state) {
        final isLoading = state is order.Loading;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.black12)),
          ),
          child: SafeArea(
            child: MyButton(
              onTap: isLoading
                  ? null
                  : () => _handleCheckout(
                        context,
                        selectedAddress,
                        selectedVoucher,
                        paymentMethod,
                      ),
              label: isLoading ? 'Đang xử lý...' : 'Đặt hàng',
              buttonColor: AppColor.primaryColor,
              isDisabled: isLoading,
            ),
          ),
        );
      },
    );
  }
}
