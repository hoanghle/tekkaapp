import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/widgets/search_history_section.dart';
import 'package:tekka_flutter_project/usecases/search_usecase.dart';

class TrendingSearchesSection extends StatelessWidget {
  final List<TrendingSearch> trending;
  final Function(String) onTrendingTap;

  const TrendingSearchesSection({
    super.key,
    required this.trending,
    required this.onTrendingTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SearchSectionTitle(
          title: 'Xu hướng',
          icon: Icons.trending_up,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: trending.map((item) => _TrendingSearchChip(
            trending: item,
            onTap: () => onTrendingTap(item.query),
          )).toList(),
        ),
      ],
    );
  }
}

class _TrendingSearchChip extends StatelessWidget {
  final TrendingSearch trending;
  final VoidCallback onTap;

  const _TrendingSearchChip({
    required this.trending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: AppColor.greyBorderColor, width: 1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          trending.query,
          style: AppTextStyle.contentStyle.copyWith(
            fontSize: 14,
            color: AppColor.blackColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
