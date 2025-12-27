part of 'product_management_bloc.dart';

@freezed
class ProductManagementState with _$ProductManagementState {
  const factory ProductManagementState.initial() = Initial;
  const factory ProductManagementState.loading() = Loading;
  const factory ProductManagementState.loaded({
    @Default([]) List<Product> deactiveProducts,
    @Default([]) List<Product> activeProducts,
    @Default(0) int selectedTabIndex,
    @Default(false) bool isLoading,
    @Default(false) bool isLoadingMore,
    @Default("") String message,
  }) = Loaded;
  const factory ProductManagementState.error(String errorMessage) = Error;

  const ProductManagementState._();

  List<Product> get activeProducts => mapOrNull(loaded: (state) => state.activeProducts) ?? [];
  List<Product> get deactiveProducts => mapOrNull(loaded: (state) => state.deactiveProducts) ?? [];
  int get selectedTabIndex => mapOrNull(loaded: (state) => state.selectedTabIndex) ?? 0;
  String get errorMessage => mapOrNull(error: (state) => state.errorMessage) ?? '';
  bool get isLoading => mapOrNull(loaded: (state) => state.isLoading) ?? false;
  bool get isLoadingMore => mapOrNull(loaded: (state) => state.isLoadingMore) ?? false;
  String get message => mapOrNull(loaded: (state) => state.message) ?? '';
}
