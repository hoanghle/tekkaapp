import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class OrderCustomerInfoSection extends StatelessWidget {
  final String userName;
  final String userAddress;
  final String userPhone;

  const OrderCustomerInfoSection({
    super.key,
    required this.userName,
    required this.userAddress,
    required this.userPhone,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'địa chỉ nhận hàng'.toUpperCase(),
          style: AppTextStyle.headerStyle.copyWith(
            color: AppColor.blackColor,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: AppBoxDecoration.cardBorderRadius,
            border: Border.all(
              color: AppColor.greyBorderColor,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    userName,
                    style: AppTextStyle.contentStyle.copyWith(
                      fontSize: AppValue.defaultFontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '($userPhone)',
                    style: AppTextStyle.contentStyle.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColor.greyIconColor,
                      fontSize: AppValue.defaultFontSize,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                userAddress,
                style: AppTextStyle.contentStyle.copyWith(
                  fontSize: AppValue.defaultFontSize,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
