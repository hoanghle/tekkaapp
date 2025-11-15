import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyButton extends StatelessWidget {
  final double width;
  final double height;
  final String label;
  final Color textColor;
  final Color buttonColor;
  final bool isDisabled;
  final VoidCallback? onTap;
  const MyButton({
    super.key,
    this.width = double.infinity,
    this.height = 45.0,
    this.label = "",
    this.textColor = AppColor.whiteColor,
    this.buttonColor = AppColor.primaryColor,
    this.onTap,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!isDisabled) {
          onTap?.call();
        }
      },
      child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: isDisabled ? AppColor.disableColor : buttonColor,
            borderRadius: AppBoxDecoration.buttonBorderRadius,
          ),
          child: Center(
            child: Text(
              label,
              style: AppTextStyle.montStyle.copyWith(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          )),
    );
  }
}
