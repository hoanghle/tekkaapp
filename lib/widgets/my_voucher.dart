import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';
import 'package:tekka_flutter_project/widgets/my_icon_button.dart';

class MyVoucher extends StatelessWidget {
  final String name;
  final String type;
  final DateTime timeStart;
  final DateTime timeEnd;
  final int minOrderValue;
  final int usedQuantity;
  final int remainingQuantity;
  final bool isAdmin;
  final bool isDisabled;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;
  final VoidCallback? onDetailedInfoTap;
  const MyVoucher({
    super.key,
    this.name = "",
    required this.timeStart,
    required this.timeEnd,
    this.usedQuantity = 0,
    this.minOrderValue = 0,
    this.remainingQuantity = 0,
    this.type = '',
    this.isAdmin = false,
    this.onDeleteTap,
    this.onEditTap,
    this.onDetailedInfoTap,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: AppBoxDecoration.cardBorderRadius,
        color: !isDisabled
            ? AppColor.primaryColor.withOpacity(0.1)
            : Colors.grey.withOpacity(0.2),
        border:
            Border.all(color: isDisabled ? Colors.grey : AppColor.primaryColor),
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontFamily: AppTextStyle.montFont,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColor.blackColor,
                            ),
                          ),
                        ),
                        if (isAdmin && isDisabled) ...[
                          const SizedBox(width: 4),
                          MyIconButton(
                              iconUrl: AppString.deleteIcon,
                              onTap: onDeleteTap),
                        ]
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Đơn tối thiểu ${NumberFormat("#,###", "vi_VN").format(minOrderValue)}đ",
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
                          onTap: onDetailedInfoTap,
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
                    const SizedBox(height: 4),
                    Text(
                      "Còn lại: $remainingQuantity",
                      style: AppTextStyle.contentStyle.copyWith(
                        fontFamily: AppTextStyle.montFont,
                        fontSize: 13,
                        color: AppColor.orangeColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isAdmin && !isDisabled)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: MyButton(
                      label: "Chỉnh sửa",
                      onTap: onEditTap,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MyButton(
                      label: "Xoá",
                      buttonColor: AppColor.alertColor,
                      onTap: onDeleteTap,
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
