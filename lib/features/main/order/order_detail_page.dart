import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_detail/order_customer_info_section.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_detail/order_detail_bottom_bar.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_detail/order_header.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_detail/order_products_section.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/order_detail/order_status_timeline.dart';
import 'package:tekka_flutter_project/features/main/order/widgets/price.dart';
import 'package:tekka_flutter_project/models/order/order_model.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

import '../../../models/role/user_role.dart';

class OrderDetailPage extends StatelessWidget {
  final Order order;

  const OrderDetailPage({
    super.key,
    required this.order,
  });

  double _calculateTotal() {
    return order.items.fold(0.0, (sum, item) => sum + (item.price.toDouble() * item.amount));
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = SessionData.mine?.role == UserRole.admin;
    final total = _calculateTotal();
    final discount = order.orderVoucher?.discountAmount.toDouble() ?? 0;
    final finalTotal = order.totalPrice.toDouble();
    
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
                  OrderHeader(order: order),
                  const SizedBox(height: 16),
                  OrderStatusTimeline(
                    status: order.status,
                    cancelReason: order.cancelReason,
                    cancelledAt: order.cancelledAt,
                  ),
                  const SizedBox(height: 16),
                  OrderCustomerInfoSection(
                    userName: order.userName,
                    userAddress: order.userAddress,
                    userPhone: order.userPhone,
                    payment: order.payment,
                  ),
                  const SizedBox(height: 16),
                  OrderProductsSection(
                    items: order.items,
                    orderId: order.id,
                    orderStatus: order.status,
                  ),
                  const SizedBox(height: 16),
                  PriceSection(
                    total: total,
                    discount: discount,
                    finalTotal: finalTotal,
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: OrderDetailBottomBar(
        order: order,
        isAdmin: isAdmin,
      ),
    );
  }
}
