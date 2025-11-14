import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/order/bloc/checkout_bloc.dart';

class PaymentMethodSection extends StatelessWidget {
  final String selectedMethod;

  const PaymentMethodSection({
    super.key,
    required this.selectedMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        'PHƯƠNG THỨC THANH TOÁN'.toUpperCase(),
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
          border: Border.all(color: AppColor.greyBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PaymentOption(
              method: 'COD',
              description: 'Thanh toán khi nhận hàng',
              isSelected: selectedMethod == 'COD',
            ),
            const SizedBox(height: 12),
            _PaymentOption(
              method: 'ZaloPay',
              description: 'Thanh toán qua ZaloPay',
              isSelected: selectedMethod == 'ZaloPay',
              enabled: false,
            ),
          ],
        ),
      )
    ]);
  }
}

class _PaymentOption extends StatelessWidget {
  final String method;
  final String description;
  final bool isSelected;
  final bool enabled;

  const _PaymentOption({
    required this.method,
    required this.description,
    required this.isSelected,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled
          ? () {
              context
                  .read<CheckoutBloc>()
                  .add(CheckoutEvent.selectPaymentMethod(method: method));
            }
          : null,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColor.primaryColor.withOpacity(0.1)
              : AppColor.whiteColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                isSelected ? AppColor.primaryColor : AppColor.greyBorderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color:
                  isSelected ? AppColor.primaryColor : AppColor.greyIconColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method,
                    style: AppTextStyle.contentStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      color: enabled
                          ? AppColor.blackColor
                          : AppColor.greyIconColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTextStyle.contentStyle.copyWith(
                      fontSize: AppValue.smallFontSize,
                      color: AppColor.greyIconColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
