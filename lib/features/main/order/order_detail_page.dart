import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/features/main/order/bloc/order_bloc.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_detail/order_customer_info_section.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_detail/order_products_section.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_detail/order_status_timeline.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_page/reject_reason_dialog.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/price.dart';
import 'package:tekka_flutter_project/models/order/order_model.dart';
import 'package:tekka_flutter_project/widgets/cart/confirm_dialog.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';

import '../../../models/role/user_role.dart';

class OrderDetailPage extends StatelessWidget {
  final Order order;

  const OrderDetailPage({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = SessionData.mine?.role == UserRole.admin;
    
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: const MyAppBar(),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: AppPadding.pageHorizontalPadding,
            child: Text(
              'chi tiết đơn hàng'.toUpperCase(),
              style: AppTextStyle.headerStyle,
            ),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: SingleChildScrollView(
              padding: AppPadding.pageHorizontalPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrderHeader(),
                  const SizedBox(height: 16),
                  OrderStatusTimeline(status: order.status),
                  const SizedBox(height: 16),
                  OrderCustomerInfoSection(
                    userName: order.userName,
                    userAddress: order.userAddress,
                    userPhone: order.userPhone,
                  ),
                  const SizedBox(height: 16),
                  OrderProductsSection(items: order.items),
                  const SizedBox(height: 16),
                  PriceSection(
                    total: order.totalPrice.toDouble(),
                    discount: order.orderVoucher?.discountAmount.toDouble() ?? 0,
                    finalTotal: order.totalPrice.toDouble(),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context, isAdmin),
    );
  }

  Widget _buildOrderHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mã đơn hàng: ${order.orderCode}',
          style: AppTextStyle.montStyle.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Thời gian đặt hàng: ${DateFormat('dd-MM-yyyy HH:mm').format(order.createdAt)}',
          style: AppTextStyle.montStyle.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TRẠNG THÁI',
          style: AppTextStyle.headerStyle.copyWith(
            color: AppColor.blackColor,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 16),
        OrderStatusTimeline(status: order.status),
      ],
    );
  }
  Widget? _buildBottomBar(BuildContext context, bool isAdmin) {
    if (!isAdmin) {
      if (order.status != 'pending') return null;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.black12)),
        ),
        child: SafeArea(
          child: MyButton(
            onTap: () => _showCancelConfirmDialog(context),
            label: 'HỦY ĐƠN HÀNG',
            buttonColor: AppColor.primaryColor,
          ),
        ),
      );
    }
    if (order.status == 'confirmed') {
      return _buildAdminConfirmedButtons(context);
    }
    return null;
  }
  Widget _buildAdminConfirmedButtons(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _showAdminRejectDialog(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColor.alertColor),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Hủy đơn hàng',
                  style: AppTextStyle.titleStyle.copyWith(
                    color: AppColor.alertColor,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _showAdminConfirmShippingDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Xác nhận giao hàng',
                  style: AppTextStyle.titleStyle.copyWith(
                    color: AppColor.whiteColor,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAdminRejectDialog(BuildContext context) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const RejectReasonDialog(),
    );
    
    if (reason != null && context.mounted) {
      context.read<OrderBloc>().add(
        OrderEvent.adminUpdateOrderStatus(
          orderId: order.id,
          status: 'cancelled',
        ),
      );
      print('Lý do từ chối đơn hàng #${order.id}: $reason');
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  void _showAdminConfirmShippingDialog(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'XÁC NHẬN GIAO HÀNG',
      message: 'Bạn có chắc chắn muốn chuyển đơn hàng sang trạng thái đang giao không?',
      cancelText: 'Không',
      confirmText: 'Xác nhận',
    );

    if (confirmed && context.mounted) {
      context.read<OrderBloc>().add(
        OrderEvent.adminUpdateOrderStatus(
          orderId: order.id,
          status: 'shipping',
        ),
      );
      
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  void _showCancelConfirmDialog(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'XÁC NHẬN HỦY ĐƠN',
      message: 'Bạn có chắc chắn muốn hủy đơn hàng này không?',
      cancelText: 'Không',
      confirmText: 'Hủy đơn',
    );

    if (confirmed && context.mounted) {
      context.read<OrderBloc>().add(
        OrderEvent.cancelOrder(orderId: order.id),
      );
      Navigator.pop(context);
    }
  }
}
