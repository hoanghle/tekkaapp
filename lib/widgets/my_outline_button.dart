import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyOutlineButton extends StatelessWidget {
  final String label;
  final double width;
  final double height;
  final Color activeColor;
  final VoidCallback? onTap;
  const MyOutlineButton({
    super.key,
    required this.label,
    this.activeColor = AppColor.primaryColor,
    this.onTap,
    this.width = double.infinity,
    this.height = 45.0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: activeColor),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: activeColor,
              fontWeight: FontWeight.w500,
              fontFamily: AppTextStyle.montFont,
            ),
          ),
        ),
      ),
    );
  }
}
