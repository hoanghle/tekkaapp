import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_option_button.dart';
import 'package:tekka_flutter_project/widgets/my_outline_button.dart';

class MyVoucher extends StatelessWidget {
  final String name;
  final String type;
  final DateTime timeStart;
  final DateTime timeEnd;
  final int minOrderValue;
  final int usedQuantity;
  final int remainingQuantity;
  final bool isMentor;
  const MyVoucher({
    super.key,
    this.name = "",
    required this.timeStart,
    required this.timeEnd,
    this.usedQuantity = 0,
    this.minOrderValue = 0,
    this.remainingQuantity = 0,
    this.type = '',
    this.isMentor = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: AppBoxDecoration.cardBorderRadius,
        color: !isMentor ? AppColor.primaryColor.withOpacity(0.1) : AppColor.whiteColor,
        border: Border.all(color: AppColor.primaryColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(
                type != "fixed"
                    ? AppString.discountPercentImage
                    : AppString.discountMoneyImage,
                width: 70,
                height: 70,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontFamily: AppTextStyle.montFont,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColor.blackColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Đơn tối thiểu ${minOrderValue.toString()}đ",
                      style: const TextStyle(
                        fontFamily: AppTextStyle.montFont,
                        fontSize: 12,
                        color: AppColor.blackColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Text(
                            "Thời gian: ${DateFormat('dd/MM/yyyy').format(timeStart)} - ${DateFormat('dd/MM/yyyy').format(timeEnd)}",
                            style: const TextStyle(
                              fontFamily: AppTextStyle.montFont,
                              fontSize: 12,
                              color: AppColor.blackColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () {
                            context.pushNamed('detail-voucher-page');
                          },
                          child: const Text(
                            "Điều kiện",
                            style: TextStyle(
                              fontFamily: AppTextStyle.montFont,
                              fontSize: 11,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Lượt sử dụng: $usedQuantity",
                      style: AppTextStyle.contentStyle.copyWith(
                        color: AppColor.primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isMentor)
            Column(
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: MyOutlineButton(
                        label: "Chỉnh sửa",
                        onTap: () {},
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MyOutlineButton(
                        label: "Xoá",
                        activeColor: AppColor.alertColor,
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}
