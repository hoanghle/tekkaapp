import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class CheckoutNoteSection extends StatelessWidget {
  final TextEditingController noteController;

  const CheckoutNoteSection({
    super.key,
    required this.noteController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'GHI CHÚ ĐƠN HÀNG',
          style: AppTextStyle.headerStyle.copyWith(
            color: AppColor.blackColor,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: AppBoxDecoration.cardBorderRadius,
            border: Border.all(color: AppColor.greyBorderColor, width: 1),
          ),
          child: TextField(
            controller: noteController,
            maxLines: 4,
            maxLength: 500,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
              hintText: 'Nhập ghi chú cho đơn hàng (tùy chọn)...',
              hintStyle: TextStyle(
                color: AppColor.greyIconColor,
                fontSize: 14,
              ),
              counterStyle: TextStyle(
                color: AppColor.greyIconColor,
                fontSize: 12,
              ),
            ),
            style: AppTextStyle.contentStyle,
          ),
        ),
      ],
    );
  }
}
