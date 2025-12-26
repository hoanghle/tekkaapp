import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';
import 'package:tekka_flutter_project/usecases/home_usecase.dart';
import 'package:tekka_flutter_project/usecases/search_usecase.dart';

part 'search_event.dart';
part 'search_state.dart';
part 'search_bloc.freezed.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final HomeUsecases _homeUsecases;
  final SearchUsecases _searchUsecases;

  String _lastQuery = '';
  int? _categoryId;

  SearchBloc(this._homeUsecases, this._searchUsecases)
      : super(const SearchState.initial()) {
    on<_LoadInitialData>(_onLoadInitialData);
    on<_SearchTextChanged>(_onSearchTextChanged);
    on<_SearchProducts>(_onSearchProducts);
    on<_LoadMoreSearchResults>(_onLoadMoreSearchResults);
    on<_ClearSearchHistory>(_onClearSearchHistory);
    on<_ClearSearch>(_onClearSearch);
  }

  Future<void> _onLoadInitialData(
    _LoadInitialData event,
    Emitter<SearchState> emit,
  ) async {
    emit(const SearchState.initial(isLoadingSuggestions: true));

    try {
      final history = await _searchUsecases.getUserSearchHistory(limit: 7);
      final trending = await _searchUsecases.getTrendingSearches(limit: 10);

      emit(SearchState.initial(
        userHistory: history,
        trending: trending,
        isLoadingSuggestions: false,
      ));
    } catch (e) {
      emit(const SearchState.initial(isLoadingSuggestions: false));
    }
  }

  Future<void> _onSearchTextChanged(
    _SearchTextChanged event,
    Emitter<SearchState> emit,
  ) async {
    final currentState = state;

    if (currentState is SearchSuccess) {
      return;
    }

    List<UserSearchHistory> userHistory = [];
    List<TrendingSearch> trending = [];

    if (currentState is Initial) {
      userHistory = currentState.userHistory;
      trending = currentState.trending;
    } else if (currentState is SuggestionsUpdated) {
      userHistory = currentState.userHistory;
      trending = currentState.trending;
    }

    final query = event.query.trim();

    if (query.isEmpty) {
      emit(SearchState.suggestionsUpdated(
        userHistory: userHistory,
        suggestions: [],
        trending: trending,
      ));
      return;
    }

    try {
      final suggestions = await _searchUsecases.getSearchSuggestions(
        query: query,
        limit: 10,
      );

      emit(SearchState.suggestionsUpdated(
        userHistory: userHistory,
        suggestions: suggestions,
        trending: trending,
      ));
    } catch (e) {
      emit(SearchState.suggestionsUpdated(
        userHistory: userHistory,
        suggestions: [],
        trending: trending,
      ));
    }
  }

  Future<void> _onSearchProducts(
    _SearchProducts event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query.trim().isEmpty && event.categoryId == null) return;

    _lastQuery = event.query.trim();
    _categoryId = event.categoryId;

    final currentState = state;
    List<UserSearchHistory> userHistory = [];
    List<SearchSuggestion> suggestions = [];
    List<TrendingSearch> trending = [];

    if (currentState is Initial) {
      userHistory = currentState.userHistory;
      suggestions = currentState.suggestions;
      trending = currentState.trending;
    } else if (currentState is SuggestionsUpdated) {
      userHistory = currentState.userHistory;
      suggestions = currentState.suggestions;
      trending = currentState.trending;
    }

    emit(const SearchState.searching());

    try {
      final products = await _homeUsecases.searchProducts(
        _lastQuery,
        page: 1,
        categoryId: _categoryId,
      );
      emit(SearchState.searchSuccess(
        products: products,
        userHistory: userHistory,
        suggestions: suggestions,
        trending: trending,
        currentPage: 1,
        hasMore: products.length >= 20,
      ));
    } catch (e) {
      emit(SearchState.searchError(
        message: 'Lỗi khi tìm kiếm: $e',
        userHistory: userHistory,
        suggestions: suggestions,
        trending: trending,
      ));
    }
  }

  Future<void> _onLoadMoreSearchResults(
    _LoadMoreSearchResults event,
    Emitter<SearchState> emit,
  ) async {
    final currentState = state;
    if (currentState is! SearchSuccess) return;
    if (currentState.isLoadingMore || !currentState.hasMore) return;

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;
      final products = await _homeUsecases.searchProducts(
        _lastQuery,
        page: nextPage,
        categoryId: _categoryId,
      );

      if (products.isEmpty) {
        emit(currentState.copyWith(
          products: [...currentState.products, ...products],
          currentPage: nextPage,
          hasMore: products.length >= 20,
          isLoadingMore: false,
        ));
      } else {
        emit(currentState.copyWith(
          products: [...currentState.products, ...products],
          currentPage: nextPage,
          hasMore: products.length >= 20,
          isLoadingMore: false,
        ));
      }
    } catch (e) {
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onClearSearchHistory(
    _ClearSearchHistory event,
    Emitter<SearchState> emit,
  ) async {
    final currentState = state;
    List<SearchSuggestion> suggestions = [];
    List<TrendingSearch> trending = [];

    if (currentState is Initial) {
      suggestions = currentState.suggestions;
      trending = currentState.trending;
    } else if (currentState is SuggestionsUpdated) {
      suggestions = currentState.suggestions;
      trending = currentState.trending;
    }

    final success = await _searchUsecases.clearUserSearchHistory();
    if (success) {
      emit(SearchState.suggestionsUpdated(
        userHistory: [],
        suggestions: suggestions,
        trending: trending,
      ));
    }
  }

  Future<void> _onClearSearch(
    _ClearSearch event,
    Emitter<SearchState> emit,
  ) async {
    final currentState = state;
    List<UserSearchHistory> userHistory = [];
    List<TrendingSearch> trending = [];

    if (currentState is SearchSuccess || currentState is SearchError) {
      if (currentState is SearchSuccess) {
        userHistory = currentState.userHistory;
        trending = currentState.trending;
      } else if (currentState is SearchError) {
        userHistory = (currentState as SearchError).userHistory;
        trending = (currentState as SearchError).trending;
      }
    }

    emit(SearchState.initial(
      userHistory: userHistory,
      trending: trending,
    ));
  }
}
