import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/core/services/session_data.dart';
import 'package:tekka_flutter_project/models/noti/unread_noti_response.dart';
import 'package:tekka_flutter_project/usecases/cart_usecase.dart';
import 'package:tekka_flutter_project/usecases/noti_usecase.dart';
import 'package:tekka_flutter_project/usecases/search_usecase.dart';

import '../../../../models/product/product_model.dart';
import '../../../../models/banner/banner_model.dart';
import '../../../../usecases/home_usecase.dart';

part 'home_event.dart';
part 'home_state.dart';
part 'home_bloc.freezed.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeUsecases _usecase = HomeUsecases();
  final NotiUsecases _notiUsecases = NotiUsecases();
  final CartUsecases _cartUsecases = CartUsecases();
  final SearchUsecases _searchUsecases = SearchUsecases();

  HomeBloc() : super(const HomeState()) {
    on<_Started>(_onStarted);
    on<_GetHomeBanners>(_onGetHomeBanners);
    on<_GetTrendingSuggestions>(_onGetTrendingSuggestions);
    on<_FetchInitialProducts>(_onFetchInitialProducts);
    on<_FetchMoreProducts>(_onFetchMoreProducts);
    on<_SearchProducts>(_onSearchProducts);
    on<_FetchUnreadNotiLength>(_onFetchUnreadNotiLength);
    on<_FetchCartLength>(_onFetchCartLength);
  }

  Future<void> _onGetHomeBanners(
    _GetHomeBanners event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(isLoadingBanners: true));
    try {
      final banners = await _usecase.getHomeBanners();
      emit(state.copyWith(
        isLoadingBanners: false,
        banners: banners,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingBanners: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onGetTrendingSuggestions(
    _GetTrendingSuggestions event,
    Emitter<HomeState> emit,
  ) async {
    try {
      final trending = await _searchUsecases.getTrendingSearches(limit: 5);
      final suggestions = trending.map((t) => t.query).toList();
      emit(state.copyWith(trendingSuggestions: suggestions));
    } catch (e) {
      // Nếu lỗi, giữ nguyên suggestions mặc định
    }
  }

  Future<void> _onFetchInitialProducts(
    _FetchInitialProducts event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(isLoadingProducts: true));
    try {
      final result = await _usecase.getHomeProducts(page: 1, limit: 10);
      emit(state.copyWith(
        isLoadingProducts: false,
        products: result.items,
        currentPage: 1,
        hasMore: result.hasMore,
        searchQuery: '',
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingProducts: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onFetchMoreProducts(
    _FetchMoreProducts event,
    Emitter<HomeState> emit,
  ) async {
    if (state.isLoadingProducts || !state.hasMore) return;
    emit(state.copyWith(isLoadingProducts: true));
    try {
      final result = await _usecase.getHomeProducts(
        page: state.currentPage + 1,
        limit: 10,
      );
      emit(state.copyWith(
        isLoadingProducts: false,
        products: [...state.products, ...result.items],
        hasMore: result.hasMore,
        currentPage: state.currentPage + 1,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingProducts: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onSearchProducts(
    _SearchProducts event,
    Emitter<HomeState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      add(const HomeEvent.fetchInitial());
      return;
    }

    emit(state.copyWith(
      isLoadingProducts: true,
      searchQuery: query,
    ));

    try {
      final products = await _usecase.searchProducts(query);
      emit(state.copyWith(
        isLoadingProducts: false,
        products: products,
        hasMore: false,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingProducts: false,
        errorMessage: 'Không thể tìm kiếm sản phẩm',
      ));
    }
  }

  FutureOr<void> _onStarted(
    _Started event,
    Emitter<HomeState> emit,
  ) async {
    try {
      emit(state.copyWith(isLoadingBanners: true));
      emit(state.copyWith(isLoadingProducts: true));
      final banners = await _usecase.getHomeBanners();
      final products = await _usecase.getHomeProducts(page: 1, limit: 10);
      final trending = await _searchUsecases.getTrendingSearches(limit: 5);
      final suggestions = trending.map((t) => t.query).toList();
      
      int unreadNotiCount = 0;
      int cartCount = 0;
      if (SessionData.mine != null) {
        final UnreadNotiResponse? unreadNoti =
            await _notiUsecases.getUnreadNotis();
        if (unreadNoti != null) {
          unreadNotiCount = unreadNoti.totalUnreadCount;
        }
        final cart = await _cartUsecases.getCart(SessionData.mine!.id);
        cartCount = cart.length;
      }
      emit(state.copyWith(
        isLoadingBanners: false,
        isLoadingProducts: false,
        banners: banners,
        products: products.items,
        trendingSuggestions: suggestions,
        currentPage: 1,
        hasMore: products.hasMore,
        unreadNotiLength: unreadNotiCount,
        cartLength: cartCount,
      ));
    } catch (e) {
      print("Error at started event : $e");
    }
  }

  FutureOr<void> _onFetchUnreadNotiLength(
    _FetchUnreadNotiLength event,
    Emitter<HomeState> emit,
  ) async {
    try {
      int unreadNotiCount = 0;
      if (SessionData.mine != null) {
        final UnreadNotiResponse? unreadNoti =
            await _notiUsecases.getUnreadNotis();
        if (unreadNoti != null) {
          unreadNotiCount = unreadNoti.totalUnreadCount;
        }
        emit(state.copyWith(unreadNotiLength: unreadNotiCount));
      }
    } catch (e) {
      print("Error at unread noti event : $e");
    }
  }

  FutureOr<void> _onFetchCartLength(
    _FetchCartLength event,
    Emitter<HomeState> emit,
  ) async {
    try {
      int cartCount = 0;
      if (SessionData.mine != null) {
        final cart = await _cartUsecases.getCart(SessionData.mine!.id);
        cartCount = cart.length;
      }
      emit(state.copyWith(cartLength: cartCount));
    } catch (e) {
      print("Error at cart event : $e");
    }
  }
}
