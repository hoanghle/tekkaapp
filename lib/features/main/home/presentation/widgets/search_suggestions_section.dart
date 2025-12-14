import 'package:flutter/material.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/widgets/search_history_section.dart';
import 'package:tekka_flutter_project/usecases/search_usecase.dart';

class SearchSuggestionsSection extends StatelessWidget {
  final List<SearchSuggestion> suggestions;
  final Function(String) onSuggestionTap;

  const SearchSuggestionsSection({
    super.key,
    required this.suggestions,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SearchSectionTitle(
          title: 'Gợi ý tìm kiếm',
          icon: Icons.auto_awesome,
        ),
        const SizedBox(height: 12),
        ...suggestions.map((suggestion) => _SearchSuggestionItem(
          suggestion: suggestion,
          onTap: () => onSuggestionTap(suggestion.query),
        )),
      ],
    );
  }
}

class _SearchSuggestionItem extends StatelessWidget {
  final SearchSuggestion suggestion;
  final VoidCallback onTap;

  const _SearchSuggestionItem({
    required this.suggestion,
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
            Icon(
              suggestion.type == 'product' ? Icons.shopping_bag_outlined : Icons.search,
              size: 20,
              color: AppColor.greyContentColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                suggestion.query,
                style: AppTextStyle.contentStyle.copyWith(
                  fontSize: 14,
                  color: AppColor.blackColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
