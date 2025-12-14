import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/widgets/search_history_section.dart';
import 'package:tekka_flutter_project/usecases/search_usecase.dart';

class UserSearchHistorySection extends StatelessWidget {
  final List<UserSearchHistory> history;
  final Function(String) onHistoryTap;
  final VoidCallback onClearAll;

  const UserSearchHistorySection({
    super.key,
    required this.history,
    required this.onHistoryTap,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SearchSectionTitle(
              title: 'Lịch sử tìm kiếm',
              icon: Icons.history,
            ),
            GestureDetector(
              onTap: onClearAll,
              child: Text(
                'Xóa tất cả',
                style: AppTextStyle.contentStyle.copyWith(
                  color: AppColor.greyContentColor,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...history.map((item) => _SearchHistoryItem(
              query: item.query,
              onTap: () => onHistoryTap(item.query),
            )),
      ],
    );
  }
}

class _SearchHistoryItem extends StatelessWidget {
  final String query;
  final VoidCallback onTap;

  const _SearchHistoryItem({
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
            bottom: BorderSide(color: AppColor.greyBorderColor, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                query,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
