part of 'search_bloc.dart';

@freezed
class SearchState with _$SearchState {
  const factory SearchState.initial({
    @Default([]) List<UserSearchHistory> userHistory,
    @Default([]) List<SearchSuggestion> suggestions,
    @Default([]) List<TrendingSearch> trending,
    @Default(false) bool isLoadingSuggestions,
  }) = Initial;

  const factory SearchState.suggestionsUpdated({
    required List<UserSearchHistory> userHistory,
    required List<SearchSuggestion> suggestions,
    required List<TrendingSearch> trending,
    @Default(false) bool isLoadingSuggestions,
  }) = SuggestionsUpdated;

  const factory SearchState.searching() = Searching;

  const factory SearchState.searchSuccess({
    required List<Product> products,
    required List<UserSearchHistory> userHistory,
    required List<SearchSuggestion> suggestions,
    required List<TrendingSearch> trending,
    @Default(1) int currentPage,
    @Default(true) bool hasMore,
    @Default(false) bool isLoadingMore,
  }) = SearchSuccess;

  const factory SearchState.searchError({
    required String message,
    required List<UserSearchHistory> userHistory,
    required List<SearchSuggestion> suggestions,
    required List<TrendingSearch> trending,
  }) = SearchError;
}
