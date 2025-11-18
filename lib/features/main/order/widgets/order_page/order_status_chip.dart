import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class OrderStatusChip extends StatelessWidget {
  final String status;

  const OrderStatusChip({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String label;

    switch (status) {
      case 'pending':
        backgroundColor = AppColor.orangeColor.withOpacity(0.2);
        textColor = AppColor.orangeColor;
        label = 'Chờ xử lý';
        break;
      case 'confirmed':
        backgroundColor = AppColor.lightBlueColor.withOpacity(0.2);
        textColor = AppColor.darkBlueColor;
        label = 'Đã xác nhận';
        break;
      case 'shipping':
        backgroundColor = AppColor.primaryColor.withOpacity(0.2);
        textColor = AppColor.primaryColor;
        label = 'Đang giao';
        break;
      case 'delivered':
        backgroundColor = AppColor.primaryColor.withOpacity(0.2);
        textColor = AppColor.primaryColor;
        label = 'ĐVVC đã giao';
        break;
      case 'completed':
        backgroundColor = AppColor.tealColor.withOpacity(0.2);
        textColor = AppColor.tealColor;
        label = 'Hoàn thành';
        break;
      case 'cancelled':
        backgroundColor = AppColor.alertColor.withOpacity(0.2);
        textColor = AppColor.alertColor;
        label = 'Đã hủy';
        break;
      default:
        backgroundColor = AppColor.greyContentColor;
        textColor = AppColor.greyIconColor;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppTextStyle.contentStyle.copyWith(
          fontSize: AppValue.smallFontSize,
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
