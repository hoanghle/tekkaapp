import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekka_flutter_project/core/constants/ui_values.dart';
import 'package:tekka_flutter_project/features/main/home/bloc/search_bloc.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/widgets/my_search_bar.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/widgets/search_suggestions_section.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/widgets/user_search_history_section.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/widgets/trending_searches_section.dart';
import 'package:tekka_flutter_project/features/main/home/presentation/widgets/search_results_grid.dart';
import 'package:tekka_flutter_project/usecases/home_usecase.dart';
import 'package:tekka_flutter_project/usecases/search_usecase.dart';
import 'package:tekka_flutter_project/widgets/my_app_bar.dart';

class SearchPage extends StatelessWidget {
  final String? initialQuery;
  final int? categoryId;
  final String? categoryName;

  const SearchPage({
    Key? key,
    this.initialQuery,
    this.categoryId,
    this.categoryName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final bloc = SearchBloc(HomeUsecases(), SearchUsecases());
        // Chỉ load initial data nếu ko có initialQuery và ko có categoryId
        if ((initialQuery == null || initialQuery!.isEmpty) && categoryId == null) {
          bloc.add(const SearchEvent.loadInitialData());
        }
        return bloc;
      },
      child: _SearchPageContent(
        initialQuery: initialQuery,
        categoryId: categoryId,
        categoryName: categoryName,
      ),
    );
  }
}

class _SearchPageContent extends StatefulWidget {
  final String? initialQuery;
  final int? categoryId;
  final String? categoryName;

  const _SearchPageContent({
    this.initialQuery,
    this.categoryId,
    this.categoryName,
  });

  @override
  State<_SearchPageContent> createState() => _SearchPageContentState();
}

class _SearchPageContentState extends State<_SearchPageContent> {
  final TextEditingController _searchController = TextEditingController();
  bool _hasAutoSearched = false;

  @override
  void initState() {
    super.initState();

    if ((widget.initialQuery != null && widget.initialQuery!.isNotEmpty) || 
        widget.categoryId != null) {
      if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
        _searchController.text = widget.initialQuery!;
      }
      _hasAutoSearched = true;
    } else {
      _searchController.addListener(_onSearchTextChanged);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_hasAutoSearched) {
      _hasAutoSearched = false;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          FocusScope.of(context).unfocus();
          context.read<SearchBloc>().add(
                SearchEvent.searchProducts(
                  widget.initialQuery ?? '',
                  categoryId: widget.categoryId,
                ),
              );
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchTextChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchTextChanged() {
    context.read<SearchBloc>().add(
          SearchEvent.searchTextChanged(_searchController.text),
        );
  }

  void _onSearch(String query) {
    if (query.trim().isEmpty) return;
    // Ẩn bàn phím khi search
    FocusScope.of(context).unfocus();
    context.read<SearchBloc>().add(
          SearchEvent.searchProducts(query, categoryId: widget.categoryId),
        );
  }

  void _onSuggestionTap(String query) {
    _searchController.removeListener(_onSearchTextChanged);
    _searchController.text = query;
    _searchController.addListener(_onSearchTextChanged);

    _onSearch(query);
  }

  void _onClearHistory() {
    context.read<SearchBloc>().add(const SearchEvent.clearSearchHistory());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.whiteColor,
      appBar: MyAppBar(
        customTitle: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: MySearchBar(
            showRotatingSuggestions: false,
            autoFocus: widget.initialQuery == null,
            controller: _searchController,
            onSearch: _onSearch,
            onTap: !_searchController.hasListeners
                ? () {
                    _searchController.addListener(_onSearchTextChanged);
                  }
                : null,
          ),
        ),
      ),
      body: Column(
        children: [
          if (widget.categoryName != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text(
                    'Đang tìm trong: ',
                    style: AppTextStyle.contentStyle.copyWith(
                      fontSize: 13,
                      color: AppColor.greyContentColor,
                    ),
                  ),
                  Text(
                    widget.categoryName!,
                    style: AppTextStyle.contentStyle.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColor.primaryColor,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      // Bỏ category filter - navigate lại SearchPage không có category
                      final query = _searchController.text.trim();
                      context.pushReplacementNamed(
                        'search-page',
                        queryParameters: {
                          if (query.isNotEmpty) 'query': query,
                        },
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        border:
                            Border.all(color: AppColor.primaryColor, width: 1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Tìm tất cả',
                        style: AppTextStyle.contentStyle.copyWith(
                          fontSize: 12,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) {
                if (state is Searching) {
                  return const Center(
                    child:
                        CircularProgressIndicator(color: AppColor.primaryColor),
                  );
                }
                if (state is SearchSuccess) {
                  return SearchResultsGrid(
                    products: state.products,
                    hasMore: state.hasMore,
                    isLoadingMore: state.isLoadingMore,
                  );
                }
                if (state is SearchError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: AppTextStyle.contentStyle.copyWith(
                        color: AppColor.greyContentColor,
                      ),
                    ),
                  );
                }
                return _buildSuggestionsView();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsView() {
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) {
        if (state is Initial && state.isLoadingSuggestions) {
          return const Center(
            child: CircularProgressIndicator(color: AppColor.primaryColor),
          );
        }

        List<UserSearchHistory> userHistory = [];
        List<SearchSuggestion> suggestions = [];
        List<TrendingSearch> trending = [];

        if (state is Initial) {
          userHistory = state.userHistory;
          suggestions = state.suggestions;
          trending = state.trending;
        } else if (state is SuggestionsUpdated) {
          userHistory = state.userHistory;
          suggestions = state.suggestions;
          trending = state.trending;
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_searchController.text.isNotEmpty &&
                  suggestions.isNotEmpty) ...[
                SearchSuggestionsSection(
                  suggestions: suggestions,
                  onSuggestionTap: _onSuggestionTap,
                ),
                const SizedBox(height: 24),
              ],
              if (_searchController.text.isEmpty && userHistory.isNotEmpty) ...[
                UserSearchHistorySection(
                  history: userHistory,
                  onHistoryTap: _onSuggestionTap,
                  onClearAll: _onClearHistory,
                ),
                const SizedBox(height: 24),
              ],
              if (trending.isNotEmpty) ...[
                TrendingSearchesSection(
                  trending: trending,
                  onTrendingTap: _onSuggestionTap,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
