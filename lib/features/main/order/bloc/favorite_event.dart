part of 'favorite_bloc.dart';

@freezed
class FavoriteEvent with _$FavoriteEvent {
  const factory FavoriteEvent.checkFavoriteStatus(int productId) = _CheckFavoriteStatus;
  const factory FavoriteEvent.toggleFavorite(int productId) = _ToggleFavorite;
  const factory FavoriteEvent.loadUserFavorites() = _LoadUserFavorites;
}
