import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/voucher/voucher_status.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';

class MyVoucher extends StatelessWidget {
  final String name;
  final String code;
  final String type;
  final DateTime timeStart;
  final DateTime timeEnd;
  final int minOrderValue;
  final int usedQuantity;
  final int remainingQuantity;
  final bool isAdmin;
  final bool isDisabled;
  final VoucherStatus status;
  final VoidCallback? onEditTap;
  final VoidCallback? onUpdateStatusTap;
  final VoidCallback? onDetailedInfoTap;
  final VoidCallback? onCreateAgainTap;
  const MyVoucher({
    super.key,
    this.name = "",
    this.code = "",
    required this.timeStart,
    required this.timeEnd,
    this.usedQuantity = 0,
    this.minOrderValue = 0,
    this.remainingQuantity = 0,
    this.type = '',
    this.isAdmin = false,
    this.onUpdateStatusTap,
    this.onEditTap,
    this.onDetailedInfoTap,
    this.isDisabled = false,
    this.onCreateAgainTap,
    this.status = VoucherStatus.active,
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
            : Colors.grey.withOpacity(0.1),
        border:
            Border.all(color: isDisabled ? Colors.grey : AppColor.primaryColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "CODE: $code",
                    style: AppTextStyle.contentStyle.copyWith(
                      color: AppColor.primaryColor,
                      fontWeight: FontWeight.w700,
                    )
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    decoration: BoxDecoration(
                      color: status.uiData.backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status.label,
                      style: AppTextStyle.contentStyle.copyWith(
                        fontSize: AppValue.smallFontSize,
                        color: status.uiData.textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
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
                      label: status == VoucherStatus.active
                          ? "Vô hiệu hóa"
                          : "Kích hoạt",
                      buttonColor: AppColor.alertColor,
                      onTap: onUpdateStatusTap,
                    ),
                  ),
                ],
              ),
            )
          else if (isDisabled)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: MyButton(
                      label: "Tạo lại",
                      onTap: onCreateAgainTap,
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
