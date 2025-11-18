import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/order/bloc/order_bloc.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_page/reject_reason_dialog.dart';
import 'package:tekka_flutter_project/models/order/order_model.dart';
import 'package:tekka_flutter_project/widgets/cart/confirm_dialog.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';

class OrderDetailBottomBar extends StatelessWidget {
  final Order order;
  final bool isAdmin;

  const OrderDetailBottomBar({
    super.key,
    required this.order,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    if (!isAdmin) {
      if (order.status == 'pending') {
        return _buildUserCancelButton(context);
      }
      if (order.status == 'delivered') {
        return _buildUserConfirmReceivedButton(context);
      }
      return const SizedBox.shrink();
    }
    
    if (order.status == 'confirmed') {
      return _buildAdminConfirmedButtons(context);
    }
    
    if (order.status == 'shipping') {
      return _buildAdminShippingButton(context);
    }
    
    return const SizedBox.shrink();
  }

  Widget _buildUserCancelButton(BuildContext context) {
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

  Widget _buildUserConfirmReceivedButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12)),
      ),
      child: SafeArea(
        child: MyButton(
          onTap: () => _showUserConfirmReceivedDialog(context),
          label: 'ĐÃ NHẬN HÀNG',
          buttonColor: AppColor.primaryColor,
        ),
      ),
    );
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

  Widget _buildAdminShippingButton(BuildContext context) {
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
                onPressed: () => _showAdminCancelShippingDialog(context),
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
                onPressed: () => _showAdminDeliveredDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Đã giao hàng',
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
          cancelReason: reason,
        ),
      );
      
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

  void _showAdminCancelShippingDialog(BuildContext context) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const RejectReasonDialog(),
    );
    
    if (reason != null && context.mounted) {
      context.read<OrderBloc>().add(
        OrderEvent.adminUpdateOrderStatus(
          orderId: order.id,
          status: 'cancelled',
          cancelReason: reason,
        ),
      );
      
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  void _showAdminDeliveredDialog(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'XÁC NHẬN ĐÃ GIAO HÀNG',
      message: 'Bạn có chắc chắn đơn hàng đã được giao thành công không?',
      cancelText: 'Không',
      confirmText: 'Xác nhận',
    );

    if (confirmed && context.mounted) {
      context.read<OrderBloc>().add(
        OrderEvent.adminUpdateOrderStatus(
          orderId: order.id,
          status: 'delivered',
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
        OrderEvent.userConfirmReceived(orderId: order.id),
      );
      Navigator.pop(context);
    }
  }
}
