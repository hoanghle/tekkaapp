import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class PriceSection extends StatelessWidget {
  final double total;
  final double discount;
  final double finalTotal;

  const PriceSection({
    super.key,
    required this.total,
    required this.discount,
    required this.finalTotal,
  });

  NumberFormat get _currencyFormat => NumberFormat('#,###', 'vi_VN');

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CHI TIẾT THANH TOÁN',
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
              PriceRow(label: 'Tổng tiền hàng', amount: total),
              const SizedBox(height: 8),
              PriceRow(label: 'Tổng tiền phí vận chuyển', amount: 0),
              const SizedBox(height: 8),
              if (discount >= 0)
                PriceRow(
                  label: 'Giảm giá',
                  amount: -discount,
                  isDiscount: true,
                ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tổng thanh toán',
                    style: AppTextStyle.titleStyle.copyWith(
                    ),
                  ),
                  Text(
                    '${_currencyFormat.format(finalTotal)} đ',
                    style: AppTextStyle.titleStyle.copyWith(
                      color: AppColor.primaryColor,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ],
          ),
        )
      ],
    );
  }
}

class PriceRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isDiscount;

  const PriceRow({
    super.key,
    required this.label,
    required this.amount,
    this.isDiscount = false,
  });

  NumberFormat get _currencyFormat => NumberFormat('#,###', 'vi_VN');

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyle.contentStyle),
        Text(
          '${amount >= 0 ? '' : ''}${_currencyFormat.format(amount.abs())} đ',
          style: AppTextStyle.contentStyle.copyWith(
            color: isDiscount ? AppColor.orangeColor : AppColor.blackColor,
            fontWeight: isDiscount ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
