part of 'home_bloc.dart';

@freezed
class HomeEvent with _$HomeEvent {
  const factory HomeEvent.started() = _Started;
  const factory HomeEvent.getHomeBanners() = _GetHomeBanners;
  const factory HomeEvent.getTrendingSuggestions() = _GetTrendingSuggestions;
  const factory HomeEvent.fetchInitial() = _FetchInitialProducts;
  const factory HomeEvent.fetchMore() = _FetchMoreProducts;
  const factory HomeEvent.searchProducts(String query) = _SearchProducts;
  const factory HomeEvent.fetchUnreadNotiLength() = _FetchUnreadNotiLength;
  const factory HomeEvent.fetchCartLength() = _FetchCartLength;
}
