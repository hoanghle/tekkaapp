import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyOptionButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isSelected;
  const MyOptionButton({
    super.key,
    required this.label,
    this.onTap,
    this.isSelected = false,
  });

  @override
  State<MyOptionButton> createState() => _MyOptionButtonState();
}

class _MyOptionButtonState extends State<MyOptionButton> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (widget.onTap != null) {
          widget.onTap!();
        }
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: widget.isSelected ? AppColor.primaryColor : AppColor.greyBorderColor),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Center(
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.isSelected ? AppColor.primaryColor : AppColor.blackColor,
              fontWeight: widget.isSelected ? FontWeight.w500 : FontWeight.normal,
              fontFamily: AppTextStyle.montFont
            ),
          ),
        ),
      ),
    );
  }
}
