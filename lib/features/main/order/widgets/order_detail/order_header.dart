import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/order/order_model.dart';

class OrderHeader extends StatelessWidget {
  final Order order;

  const OrderHeader({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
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
          'Thời gian đặt hàng: ${DateFormat('dd-MM-yyyy HH:mm').format(order.createdAt.toLocal())}',
          style: AppTextStyle.montStyle.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        if (order.completedAt != null) ...[
          const SizedBox(height: 4),
          Text(
            'Hoàn thành đơn hàng: ${DateFormat('dd-MM-yyyy HH:mm').format(order.completedAt!.toLocal())}',
            style: AppTextStyle.montStyle.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 16,
              color: AppColor.blackColor,
            ),
          ),
        ],
      ],
    );
  }
}
