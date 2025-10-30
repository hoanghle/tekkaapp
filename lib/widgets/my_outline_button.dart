import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class MyOutlineButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isSelected;
  const MyOutlineButton({
    super.key,
    required this.label,
    this.onTap,
    this.isSelected = false,
  });

  @override
  State<MyOutlineButton> createState() => _MyOutlineButtonState();
}

class _MyOutlineButtonState extends State<MyOutlineButton> {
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
        child: Text(
          widget.label,
          style: TextStyle(
            color: widget.isSelected ? AppColor.primaryColor : AppColor.blackColor,
            fontWeight: widget.isSelected ? FontWeight.w500 : FontWeight.normal,
            fontFamily: AppTextStyle.montFont
          ),
        ),
      ),
    );
  }
}
