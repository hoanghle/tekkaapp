import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/widgets/my_button.dart';

class LoginRequiredDialog extends StatelessWidget {
  final VoidCallback? onConfirm;

  const LoginRequiredDialog({
    super.key,
    this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
        side: const BorderSide(
          color: AppColor.primaryColor,
          width: 1.0,
        ),
      ),
      insetPadding: AppPadding.pageHorizontalPadding,
      child: Container(
        padding: AppPadding.pageHorizontalPadding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.0),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Text(
              "Bạn chưa đăng nhập".toUpperCase(),
              style: AppTextStyle.headerStyle,
            ),
            const SizedBox(height: 16),
            const Text(
              "Vui lòng đăng nhập để sử dụng tính năng này!",
              style: AppTextStyle.contentStyle,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: MyButton(
                    label: "Hủy",
                    buttonColor: AppColor.alertColor,
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                const SizedBox(width: 24.0),
                Expanded(
                  child: MyButton(
                    label: "Đăng nhập",
                    onTap: () {
                      Navigator.pop(context);
                      if (onConfirm != null) {
                        onConfirm!();
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
          ],
        ),
      ),
    );
  }
}
