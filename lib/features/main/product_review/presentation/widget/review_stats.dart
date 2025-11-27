import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/models/product_review/review_stats_model.dart';

class ReviewStatsWidget extends StatelessWidget {
  final ReviewStats stats;
  final Function(int?)? onFilterChanged;
  final int? currentFilter;
  final EdgeInsetsGeometry? padding;

  const ReviewStatsWidget({
    super.key,
    required this.stats,
    this.onFilterChanged,
    this.currentFilter,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final totalReviews = stats.ratingCounts.values.fold(0, (sum, count) => sum + count);

    return Container(
      padding: padding ?? const EdgeInsets.symmetric(vertical: 8),
      color: AppColor.whiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Đánh giá sản phẩm',
            style: AppTextStyle.lableStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Column(
                children: [
                  Text(
                    stats.ratingAvg.toStringAsFixed(1),
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: AppColor.primaryColor,
                    ),
                  ),
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < stats.ratingAvg.floor()
                            ? Icons.star
                            : Icons.star_border,
                        size: 20,
                        color: AppColor.starColor,
                      );
                    }),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$totalReviews đánh giá',
                    style: AppTextStyle.montStyle.copyWith(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  children: List.generate(5, (index) {
                    final star = 5 - index;
                    final count = stats.ratingCounts[star.toString()] ?? 0;
                    final percentage = totalReviews > 0 ? (count / totalReviews) : 0.0;
                    
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Text(
                            '$star',
                            style: AppTextStyle.montStyle.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.star, size: 12, color: AppColor.starColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: percentage,
                              backgroundColor: Colors.grey[200],
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColor.starColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 30,
                            child: Text(
                              '$count',
                              style: AppTextStyle.montStyle.copyWith(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
          if (onFilterChanged != null) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterChip(
                  label: 'Tất cả',
                  isSelected: currentFilter == null,
                  onTap: () => onFilterChanged!(null),
                ),
                ...List.generate(5, (index) {
                  final star = 5 - index;
                  return _FilterChip(
                    label: '$star ⭐',
                    isSelected: currentFilter == star,
                    onTap: () => onFilterChanged!(star),
                  );
                }),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColor.primaryColor : Colors.white,
          border: Border.all(
            color: isSelected ? AppColor.primaryColor : AppColor.greyBorderColor,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: AppTextStyle.montStyle.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}
