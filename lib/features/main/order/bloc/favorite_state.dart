part of 'favorite_bloc.dart';

@freezed
class FavoriteState with _$FavoriteState {
  const factory FavoriteState.initial() = Initial;
  const factory FavoriteState.loading() = FavoriteLoading;
  const factory FavoriteState.loaded({
    required Set<int> favoritedProductIds,
    List<Product>? favoriteProducts,
  }) = FavoriteLoaded;
  const factory FavoriteState.error(String message) = FavoriteError;
}
