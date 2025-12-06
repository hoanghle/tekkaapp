import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../models/product/product_model.dart';
import '../../../../usecases/favorite_usecase.dart';

part 'favorite_event.dart';
part 'favorite_state.dart';
part 'favorite_bloc.freezed.dart';

class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final FavoriteUsecase _favoriteUsecase = FavoriteUsecase();
  final Set<int> _favoritedProductIds = {};

  FavoriteBloc() : super(const FavoriteState.initial()) {
    on<_CheckFavoriteStatus>(_onCheckFavoriteStatus);
    on<_ToggleFavorite>(_onToggleFavorite);
    on<_LoadUserFavorites>(_onLoadUserFavorites);
  }

  Future<void> _onCheckFavoriteStatus(
      _CheckFavoriteStatus event,
      Emitter<FavoriteState> emit,
      ) async {
    try {
      final favorites = await _favoriteUsecase.getUserFavorites();
      _favoritedProductIds.clear();
      _favoritedProductIds.addAll(favorites.map((p) => p.id));
      emit(FavoriteState.loaded(favoritedProductIds: Set.from(_favoritedProductIds)));
    } catch (e) {
      emit(FavoriteState.error("Lỗi khi kiểm tra trạng thái yêu thích: $e"));
    }
  }

  Future<void> _onToggleFavorite(
      _ToggleFavorite event,
      Emitter<FavoriteState> emit,
      ) async {
    try {
      final isFavorited = _favoritedProductIds.contains(event.productId);
      bool success;

      if (isFavorited) {
        success = await _favoriteUsecase.removeFromFavorites(event.productId);
        if (success) {
          _favoritedProductIds.remove(event.productId);
        }
      } else {
        success = await _favoriteUsecase.addToFavorites(event.productId);
        if (success) {
          _favoritedProductIds.add(event.productId);
        }
      }

      if (success) {
        emit(FavoriteState.loaded(favoritedProductIds: Set.from(_favoritedProductIds)));
      } else {
        emit(FavoriteState.error("Không thể cập nhật trạng thái yêu thích"));
      }
    } catch (e) {
      emit(FavoriteState.error("Lỗi: $e"));
    }
  }

  Future<void> _onLoadUserFavorites(
      _LoadUserFavorites event,
      Emitter<FavoriteState> emit,
      ) async {
    emit(const FavoriteState.loading());
    try {
      final favorites = await _favoriteUsecase.getUserFavorites();
      _favoritedProductIds.clear();
      _favoritedProductIds.addAll(favorites.map((p) => p.id));
      emit(FavoriteState.loaded(
        favoritedProductIds: Set.from(_favoritedProductIds),
        favoriteProducts: favorites,
      ));
    } catch (e) {
      emit(FavoriteState.error("Lỗi khi tải danh sách yêu thích: $e"));
    }
  }

  bool isFavorited(int productId) {
    return _favoritedProductIds.contains(productId);
  }
}

