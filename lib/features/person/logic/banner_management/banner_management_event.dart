part of 'banner_management_bloc.dart';

@freezed
class BannerManagementEvent with _$BannerManagementEvent {
  const factory BannerManagementEvent.started() = _Started;
  
  const factory BannerManagementEvent.createBanner({
    required String title,
    required File imageFile,
    required String type,
    String? linkValue,
    required int displayOrder,
  }) = _CreateBanner;
  
  const factory BannerManagementEvent.updateBanner({
    required int id,
    required String title,
    File? imageFile,
    required String type,
    String? linkValue,
    required int displayOrder,
  }) = _UpdateBanner;
  
  const factory BannerManagementEvent.deleteBanner(int id) = _DeleteBanner;
  
  const factory BannerManagementEvent.toggleActive(int id) = _ToggleActive;
  
  const factory BannerManagementEvent.reorderBanners(
    List<Map<String, dynamic>> bannerOrders,
  ) = _ReorderBanners;
  
  const factory BannerManagementEvent.searchProducts({
    required String query,
  }) = _SearchProducts;
  
  const factory BannerManagementEvent.getAllProducts() = _GetAllProducts;
}
