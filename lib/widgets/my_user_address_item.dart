import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class UserAddressItem extends StatelessWidget {
  final String userName;
  final String userPhone;
  final String detailedAddress;
  final String provinceName;
  final String districtName;
  final String wardName;
  final bool isDefaultAddress;

  const UserAddressItem({
    super.key,
    required this.userName,
    required this.userPhone,
    required this.detailedAddress,
    required this.provinceName,
    required this.districtName,
    required this.wardName,
    required this.isDefaultAddress,
  });

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              userName,
              style: AppTextStyle.contentStyle
                  .copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            Text(
              "($userPhone)",
              style: AppTextStyle.contentStyle.copyWith(color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          detailedAddress,
          style: AppTextStyle.contentStyle.copyWith(
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "$wardName, $districtName, $provinceName",
          style: AppTextStyle.contentStyle.copyWith(
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Visibility(
          visible: isDefaultAddress,
          child: Container(
            width: size.width * 0.2,
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: AppColor.primaryColor),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: Text(
                "Mặc định",
                style: AppTextStyle.contentStyle.copyWith(
                  fontSize: 12,
                  color: AppColor.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
