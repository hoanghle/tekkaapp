import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyProductOption extends StatelessWidget {
  final String productName;
  final int price;
  final int quantity;
  final bool isSelected;
  final String? image;
  final Function(bool)? onCheck;
  const MyProductOption({
    super.key,
    this.productName = "",
    this.price = 0,
    this.quantity = 0,
    this.isSelected = false,
    this.onCheck,
    this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8.0, 16.0, 16.0, 16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: isSelected ? AppColor.primaryColor : AppColor.greyBorderColor,
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: isSelected,
            activeColor: AppColor.primaryColor,
            onChanged: (value) {
              if (onCheck != null) {
                onCheck!(value!);
              }
            },
          ),
          const SizedBox(width: 8),
          image == null
              ? Image.asset(
                  AppString.logoApp,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                )
              : Image.network(
                  image!,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  style: AppTextStyle.contentStyle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 10),
                Text(
                  "${NumberFormat.currency(locale: 'vi').format(price)} đ",
                  style: AppTextStyle.contentStyle.copyWith(
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "SL: $quantity",
                  style: AppTextStyle.contentStyle.copyWith(
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
