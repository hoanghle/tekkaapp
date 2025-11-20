import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../models/product/product_model.dart';
import '../../../../usecases/home_usecase.dart';

part 'home_event.dart';
part 'home_state.dart';
part 'home_bloc.freezed.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeUsecases _usecase = HomeUsecases();

  HomeBloc() : super(const HomeState()) {
    on<_GetHomeBanners>(_onGetHomeBanners);
    on<_FetchInitialProducts>(_onFetchInitialProducts);
    on<_FetchMoreProducts>(_onFetchMoreProducts);
    on<_SearchProducts>(_onSearchProducts);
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

}
