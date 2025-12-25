import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/features/main/order/bloc/order_bloc.dart';
import 'package:tekka_flutter_project/features/main/order/order_detail_page.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_page/order_status_chip.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_page/reject_reason_dialog.dart';
import 'package:tekka_flutter_project/models/order/order_model.dart';
import 'package:tekka_flutter_project/usecases/review_usecase.dart';
import 'package:tekka_flutter_project/widgets/cart/confirm_dialog.dart';

import '../../../product_review/bloc/review_bloc.dart';
import '../../../product_review/presentation/order_review_page.dart';

class OrderCard extends StatefulWidget {
  final Order order;
  final bool isAdminView;

  const OrderCard({
    super.key,
    required this.order,
    this.isAdminView = false,
  });

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _isExpanded = false;
  bool _isCheckingReviews = false;
  bool _allReviewed = false;
  final ReviewUseCase _reviewUseCase = ReviewUseCase();

  NumberFormat get _currencyFormat => NumberFormat('#,###', 'vi_VN');

  @override
  void initState() {
    super.initState();
    if (widget.order.status == 'completed') {
      _checkAllReviewed();
    }
  }

  Future<void> _checkAllReviewed() async {
    setState(() => _isCheckingReviews = true);

    try {
      bool allReviewed = true;

      for (var item in widget.order.items) {
        final product = item.product;
        if (product != null) {
          final isReviewed = await _reviewUseCase.checkReviewed(
            orderId: widget.order.id,
            productId: product.id,
          );

          if (!isReviewed) {
            allReviewed = false;
            break;
          }
        }
      }

      if (mounted) {
        setState(() {
          _allReviewed = allReviewed;
          _isCheckingReviews = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCheckingReviews = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: AppBoxDecoration.cardBorderRadius,
        border: Border.all(color: AppColor.greyBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColor.secondaryColor.withOpacity(0.3),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long,
                      size: 16,
                      color: AppColor.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.order.orderCode,
                      style: AppTextStyle.subTitleStyle.copyWith(
                        color: AppColor.primaryColor,
                      ),
                    ),
                  ],
                ),
                OrderStatusChip(status: widget.order.status),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...List.generate(
                  _isExpanded ? widget.order.items.length : 1,
                  (index) => _buildProductItem(widget.order.items[index]),
                ),
                if (widget.order.items.length > 1) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isExpanded ? 'Thu gọn' : 'Xem thêm',
                          style: AppTextStyle.contentStyle.copyWith(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          _isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppColor.primaryColor,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                if (widget.isAdminView) ..._buildCustomerInfo(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tổng số tiền (${widget.order.amount} sản phẩm):',
                      style: AppTextStyle.contentStyle,
                    ),
                    Text(
                      '${_currencyFormat.format(widget.order.totalPrice)}đ',
                      style: AppTextStyle.titleStyle.copyWith(
                        color: AppColor.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (widget.isAdminView)
                  _buildAdminButtons(context)
                else
                  _buildUserButtons(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductItem(dynamic item) {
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
      child: GestureDetector(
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
    );
  }

  List<Widget> _buildCustomerInfo() {
    return [
      _buildInfoRow(Icons.person_outline, widget.order.userName),
      const SizedBox(height: 6),
      _buildInfoRow(Icons.phone_outlined, widget.order.userPhone),
      const SizedBox(height: 6),
      _buildInfoRow(Icons.location_on_outlined, widget.order.userAddress,
          maxLines: 2),
      const SizedBox(height: 6),
      _buildInfoRow(
        Icons.payment_outlined,
        'Hình thức thanh toán: ${_getPaymentMethodText(widget.order.payment)}',
      ),
      const SizedBox(height: 12),
      const Divider(height: 1),
      const SizedBox(height: 12),
    ];
  }

  String _getPaymentMethodText(String payment) {
    switch (payment.toLowerCase()) {
      case 'cod':
        return 'COD';
      case 'banking':
        return 'Chuyển khoản ngân hàng';
      case 'momo':
        return 'Ví MoMo';
      case 'zalopay':
        return 'ZaloPay';
      default:
        return payment.toUpperCase();
    }
  }

  Widget _buildInfoRow(IconData icon, String text, {int maxLines = 1}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColor.greyIconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyle.contentStyle.copyWith(fontSize: 13),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildAdminButtons(BuildContext context) {
    if (widget.order.status != 'pending') {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (newContext) => BlocProvider.value(
                  value: context.read<OrderBloc>(),
                  child: OrderDetailPage(order: widget.order),
                ),
              ),
            );
          },
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColor.primaryColor),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            'Xem chi tiết',
            style: AppTextStyle.contentStyle.copyWith(
              color: AppColor.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => _showRejectReasonDialog(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColor.alertColor),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Từ chối',
              style: AppTextStyle.contentStyle.copyWith(
                color: AppColor.alertColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () => _showCancelConfirmDialog(
              context,
              title: 'XÁC NHẬN ĐƠN HÀNG',
              message: 'Bạn có chắc chắn muốn xác nhận đơn hàng này không?',
              onConfirm: () {
                context.read<OrderBloc>().add(
                      OrderEvent.adminUpdateOrderStatus(
                        orderId: widget.order.id,
                        status: 'confirmed',
                      ),
                    );
              },
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: Text(
              'Xác nhận',
              style: AppTextStyle.contentStyle.copyWith(
                color: AppColor.whiteColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserButtons(BuildContext context) {
    final canCancel = widget.order.status == 'pending';
    final isDelivered = widget.order.status == 'delivered';
    final isCompleted = widget.order.status == 'completed';

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (newContext) => BlocProvider.value(
                    value: context.read<OrderBloc>(),
                    child: OrderDetailPage(order: widget.order),
                  ),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColor.primaryColor),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Xem chi tiết',
              style: AppTextStyle.contentStyle.copyWith(
                color: AppColor.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: isCompleted
                ? (_isCheckingReviews || _allReviewed
                    ? null
                    : () => _navigateToReviewPage(context))
                : (isDelivered
                    ? () => _showUserConfirmReceivedDialog(context)
                    : (canCancel
                        ? () => _showCancelConfirmDialog(
                              context,
                              title: 'XÁC NHẬN HỦY ĐƠN',
                              message:
                                  'Bạn có chắc chắn muốn hủy đơn hàng này không?',
                            )
                        : null)),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  (isCompleted && !_isCheckingReviews && !_allReviewed) ||
                          isDelivered ||
                          canCancel
                      ? AppColor.primaryColor
                      : AppColor.greyIconColor,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: _isCheckingReviews
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    isCompleted
                        ? (_allReviewed ? 'Đã đánh giá' : 'Đánh giá')
                        : (isDelivered ? 'Đã nhận hàng' : 'Hủy đơn hàng'),
                    style: AppTextStyle.contentStyle.copyWith(
                      color: AppColor.whiteColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  void _showRejectReasonDialog(BuildContext context) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const RejectReasonDialog(),
    );

    if (reason != null && context.mounted) {
      context.read<OrderBloc>().add(
            OrderEvent.adminUpdateOrderStatus(
              orderId: widget.order.id,
              status: 'cancelled',
              cancelReason: reason,
            ),
          );
    }
  }

  void _showCancelConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onConfirm,
  }) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: title,
      message: message,
      cancelText: 'Không',
      confirmText: 'Xác nhận',
    );
    if (confirmed && context.mounted) {
      if (onConfirm != null) {
        onConfirm();
      } else {
        context.read<OrderBloc>().add(
              OrderEvent.cancelOrder(orderId: widget.order.id),
            );
      }
    }
  }

  void _showUserConfirmReceivedDialog(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'XÁC NHẬN ĐÃ NHẬN HÀNG',
      message: 'Bạn đã nhận được hàng và hài lòng với đơn hàng này?',
      cancelText: 'Chưa',
      confirmText: 'Đã nhận',
    );

    if (confirmed && context.mounted) {
      context.read<OrderBloc>().add(
            OrderEvent.userConfirmReceived(orderId: widget.order.id),
          );
    }
  }

  void _navigateToReviewPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (_) => ReviewBloc(),
          child: OrderReviewPage(
            orderId: widget.order.id,
            orderItems: widget.order.items,
          ),
        ),
      ),
    );
  }
}
