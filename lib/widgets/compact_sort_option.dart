import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../core/constants/ui_values.dart';

class CompactSortOption extends StatelessWidget {
  final IconData? icon;
  final String? svgIcon;
  final Color? iconColor;
  final String value;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const CompactSortOption({
    super.key,
    this.icon,
    this.svgIcon,
    this.iconColor,
    required this.value,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColor.primaryColor : AppColor.whiteColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColor.primaryColor : AppColor.greyBorderColor,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (svgIcon != null) ...[
              SvgPicture.asset(
                svgIcon!,
                width: 18,
                height: 18,
                colorFilter: ColorFilter.mode(
                  isSelected
                      ? AppColor.whiteColor
                      : (iconColor ?? AppColor.blackColor.withOpacity(0.7)),
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 8),
            ] else if (icon != null) ...[
              Icon(
                icon!,  // Add ! since we checked null above
                size: 18,
                color: isSelected
                    ? AppColor.whiteColor
                    : (iconColor ?? AppColor.blackColor.withOpacity(0.7)),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              title,
              style: AppTextStyle.montStyle.copyWith(
                fontSize: 14,
                color: isSelected ? AppColor.whiteColor : AppColor.blackColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );  }
}