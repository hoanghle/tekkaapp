part of 'banner_management_bloc.dart';

@freezed
class BannerManagementState with _$BannerManagementState {
  const factory BannerManagementState.initial() = Initial;
  
  const factory BannerManagementState.loading() = Loading;
  
  const factory BannerManagementState.loaded({
    required List<BannerModel> banners,
    String? message,
  }) = Loaded;
  
  const factory BannerManagementState.loadedProducts({
    required List<BannerModel> banners,
    required List<Product> products,
  }) = LoadedProducts;
  
  const factory BannerManagementState.error(String errorMessage) = Error;
}
