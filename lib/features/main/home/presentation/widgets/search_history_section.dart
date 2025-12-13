import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';

class SearchSectionTitle extends StatelessWidget {
  final String title;
  final IconData? icon;

  const SearchSectionTitle({
    super.key,
    required this.title,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColor.primaryColor,
        ),
        const SizedBox(width: 4),
        Text(
          title,
          style: AppTextStyle.lableStyle.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColor.blackColor,
          ),
        ),
      ],
    );
  }
}

class SearchHistoryItem extends StatelessWidget {
  final String query;
  final VoidCallback onTap;

  const SearchHistoryItem({
    super.key,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColor.greyBorderColor,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.history,
              size: 20,
              color: AppColor.greyContentColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                query,
                style: AppTextStyle.contentStyle.copyWith(
                  fontSize: 14,
                  color: AppColor.blackColor,
                ),
              ),
            ),
            const Icon(
              Icons.north_west,
              size: 16,
              color: AppColor.greyContentColor,
            ),
          ],
        ),
      ),
    );
  }
}
