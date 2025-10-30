import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/strings.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyProductOption extends StatelessWidget {
  const MyProductOption({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8.0, 16.0, 16.0, 16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: AppColor.primaryColor,
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: true,
            activeColor: AppColor.primaryColor,
            onChanged: (value) {},
          ),
          const SizedBox(width: 8),
          Image.asset(
            AppString.logoApp,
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
                  "Tên sản phẩm mẫu 1",
                  style: AppTextStyle.contentStyle.copyWith(
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "200.000 đ",
                  style: AppTextStyle.contentStyle.copyWith(
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "SL: 100",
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
