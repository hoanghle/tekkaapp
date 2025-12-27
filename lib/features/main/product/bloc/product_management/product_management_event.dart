part of 'product_management_bloc.dart';

@freezed
class ProductManagementEvent with _$ProductManagementEvent {
  const factory ProductManagementEvent.started() = _Started;
  const factory ProductManagementEvent.getProducts({
    required int limit,
    required int isActive,
    String? search,
  }) = _GetProducts;
  const factory ProductManagementEvent.activateProduct(int productId) = _ActivateProduct;
  const factory ProductManagementEvent.deactivateProduct(int productId) = _DeactivateProduct;
  const factory ProductManagementEvent.searchProduct(String query) = _SearchProduct;
  const factory ProductManagementEvent.changeTab(int tabIndex, String? search) = _ChangeTab;
  const factory ProductManagementEvent.refreshList(int tabIndex, String? search) = _RefreshList;
}