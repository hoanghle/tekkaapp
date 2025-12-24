import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/product/product_model.dart';
import 'package:tekka_flutter_project/usecases/category_usecase.dart';

part 'product_management_event.dart';
part 'product_management_state.dart';
part 'product_management_bloc.freezed.dart';

class ProductManagementBloc
    extends Bloc<ProductManagementEvent, ProductManagementState> {
  final CategoryUsecases _categoryUsecases = CategoryUsecases();
  int currentPage = 1;

  ProductManagementBloc() : super(const ProductManagementState.initial()) {
    on<_Started>(_handleStarted);
    on<_GetProducts>(_handleGetProducts);
    on<_ChangeTab>(_handleChangeTab);
    on<_RefreshList>(_handleRefreshList);
    on<_ActivateProduct>(_handleActivateProduct);
    on<_DeactivateProduct>(_handleDeactivateProduct);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<ProductManagementState> emit,
  ) async {
    try {
      emit(const ProductManagementState.loading());
      final List<Product> products =
          await _categoryUsecases.getAllProductsByAdminRole();
      emit(ProductManagementState.loaded(
        activeProducts: products,
        selectedTabIndex: 0,
      ));
    } catch (e) {
      print("Error at _handleStarted: $e");
      emit(ProductManagementState.error("Lỗi khởi tạo: $e"));
    }
  }

  FutureOr<void> _handleGetProducts(
    _GetProducts event,
    Emitter<ProductManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const ProductManagementState.loading());
        final List<Product> products =
            await _categoryUsecases.getAllProductsByAdminRole(
          isActive: event.isActive,
          search: event.search ?? "",
          page: currentPage,
        );
        emit(loadedState.copyWith(activeProducts: products));
      }
    } catch (e) {
      print("Error at _handleGetProducts: $e");
      emit(ProductManagementState.error("Đã có lỗi xảy ra: $e"));
    }
  }

  FutureOr<void> _handleChangeTab(
    _ChangeTab event,
    Emitter<ProductManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(
          loadedState.copyWith(
            selectedTabIndex: event.tabIndex,
            isLoading: true,
          ),
        );
        currentPage = 1;
        final products = await _categoryUsecases.getAllProductsByAdminRole(
          isActive: event.tabIndex == 0 ? 1 : 0,
          search: event.search ?? "",
          page: currentPage,
        );
        if (event.tabIndex == 0) {
          emit(
            loadedState.copyWith(
              selectedTabIndex: event.tabIndex,
              isLoading: false,
              activeProducts: products,
            ),
          );
        } else {
          emit(
            loadedState.copyWith(
              selectedTabIndex: event.tabIndex,
              isLoading: false,
              deactiveProducts: products,
            ),
          );
        }
      }
    } catch (e) {
      print("Error at _handleChangeTab: $e");
      emit(ProductManagementState.error("Đã có lỗi xảy ra: $e"));
    }
  }

  FutureOr<void> _handleRefreshList(
    _RefreshList event,
    Emitter<ProductManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const ProductManagementState.loading());
        final List<Product> products =
            await _categoryUsecases.getAllProductsByAdminRole(
          isActive: state.selectedTabIndex == 0 ? 1 : 0,
          search: event.search ?? "",
          page: currentPage,
        );
        if (state.selectedTabIndex == 0) {
          emit(loadedState.copyWith(activeProducts: products));
        } else {
          emit(loadedState.copyWith(deactiveProducts: products));
        }
      }
    } catch (e) {
      print("Error at _handleRefreshList: $e");
      emit(ProductManagementState.error("Đã có lỗi xảy ra: $e"));
    }
  }

  FutureOr<void> _handleActivateProduct(
    _ActivateProduct event,
    Emitter<ProductManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final success = await _categoryUsecases.updateActiveProduct(
          id: event.productId,
          isActive: 1,
        );

        if (success == true) {
          final products = await _categoryUsecases.getAllProductsByAdminRole(
            isActive: state.selectedTabIndex == 0 ? 1 : 0,
            page: currentPage,
          );
          if (state.selectedTabIndex == 0) {
            emit(ProductManagementState.loaded(
              activeProducts: products,
              selectedTabIndex: 0,
            ));
          } else {
            emit(ProductManagementState.loaded(
              deactiveProducts: products,
              selectedTabIndex: 1,
            ));
          }
        } else {
          emit(loadedState.copyWith(message: "Đã có lỗi xảy ra, vui lòng thử lại!"));
          emit(loadedState.copyWith(message: ""));
        }
      }
    } catch (e) {
      print("Error at _handleActivateProduct: $e");
      emit(ProductManagementState.error("Đã có lỗi xảy ra: $e"));
    }
  }

  FutureOr<void> _handleDeactivateProduct(
    _DeactivateProduct event,
    Emitter<ProductManagementState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        final success = await _categoryUsecases.updateActiveProduct(
          id: event.productId,
          isActive: 0,
        );

        if (success) {
          final products = await _categoryUsecases.getAllProductsByAdminRole(
            isActive: state.selectedTabIndex == 0 ? 1 : 0,
            page: currentPage,
          );
          if (state.selectedTabIndex == 0) {
            emit(ProductManagementState.loaded(
              activeProducts: products,
              selectedTabIndex: 0,
            ));
          } else {
            emit(ProductManagementState.loaded(
              deactiveProducts: products,
              selectedTabIndex: 1,
            ));
          }
        } else {
          emit(loadedState.copyWith(message: "Đã có lỗi xảy ra, vui lòng thử lại!"));
          emit(loadedState.copyWith(message: ""));
        }
      }
    } catch (e) {
      print("Error at _handleDeactivateProduct: $e");
      emit(ProductManagementState.error("Đã có lỗi xảy ra: $e"));
    }
  }
}
