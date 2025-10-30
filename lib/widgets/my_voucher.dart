import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyVoucher extends StatelessWidget {
  const MyVoucher({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: AppBoxDecoration.cardBorderRadius,
        color: AppColor.primaryColor.withOpacity(0.1),
        border: Border.all(color: AppColor.primaryColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(
                AppString.discountMoneyImage,
                width: 70,
                height: 70,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Giảm 100.000đ",
                      style: TextStyle(
                        fontFamily: AppTextStyle.montFont,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColor.blackColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Đơn tối thiểu 3.000.000đ",
                      style: TextStyle(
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
                            "Thời gian: 26.10.2023 - 31.10.2023",
                            style: TextStyle(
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
                    Row(
                      children: [
                        Text(
                          "Còn lại: 23",
                          style: AppTextStyle.contentStyle.copyWith(
                            color: AppColor.primaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColor.greyBorderColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "Lượt sử dụng: 2",
                          style: AppTextStyle.contentStyle.copyWith(
                            color: AppColor.orangeColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
