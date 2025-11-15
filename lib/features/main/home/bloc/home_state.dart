part of 'home_bloc.dart';

@freezed
class HomeState with _$HomeState {
  const factory HomeState({
    @Default([]) List<Product> products,
    @Default([]) List<String> banners,
    @Default(false) bool isLoadingProducts,
    @Default(false) bool isLoadingBanners,
    @Default(false) bool hasMore,
    @Default(1) int currentPage,
    @Default('') String searchQuery,
    String? errorMessage,
  }) = _HomeState;
}
