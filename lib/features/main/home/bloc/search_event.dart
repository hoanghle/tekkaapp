part of 'search_bloc.dart';

@freezed
class SearchEvent with _$SearchEvent {
  const factory SearchEvent.loadInitialData() = _LoadInitialData;
  const factory SearchEvent.searchTextChanged(String query) =
      _SearchTextChanged;
  const factory SearchEvent.searchProducts(String query, {int? categoryId}) =
      _SearchProducts;
  const factory SearchEvent.loadMoreSearchResults() = _LoadMoreSearchResults;
  const factory SearchEvent.clearSearchHistory() = _ClearSearchHistory;
  const factory SearchEvent.clearSearch() = _ClearSearch;
}
