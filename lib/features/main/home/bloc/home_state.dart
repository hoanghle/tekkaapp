part of 'home_bloc.dart';

@freezed
class HomeState with _$HomeState {
  const factory HomeState({
    @Default([]) List<Product> products,
    @Default([]) List<BannerModel> banners,
    @Default([]) List<String> trendingSuggestions,
    @Default(0) int cartLength,
    @Default(0) int unreadNotiLength, 
    @Default(false) bool isLoadingProducts,
    @Default(false) bool isLoadingBanners,
    @Default(false) bool hasMore,
    @Default(1) int currentPage,
    @Default('') String searchQuery,
    String? errorMessage,
  }) = _HomeState;
}
