part of 'admin_voucher_bloc.dart';

@freezed
class AdminVoucherEvent with _$AdminVoucherEvent {
  const factory AdminVoucherEvent.started() = _Started;
  const factory AdminVoucherEvent.getVouchers() = _GetVouchers;
  const factory AdminVoucherEvent.createVoucher({
    @Default("") String code,
    @Default("") String name,
    @Default("") String value,
    @Default("") String description,
    @Default("") String timeStart,
    @Default("") String timeEnd,
    @Default(0) int type,
    @Default(0) int applyScope,
    @Default("") String minOrderValue,
    @Default("") String totalQuantity,
    @Default("") String userLimtValue,
    @Default(true) bool isActive,
    @Default(false) bool isRequired,
    String? maxDiscountValue,
    List<int>? categoryIds,
    List<int>? productIds,
  }) = _CreateVoucher;
  const factory AdminVoucherEvent.updateVoucher({
    required int id,
    @Default("") String code,
    @Default("") String name,
    @Default("") String value,
    @Default("") String description,
    @Default("") String timeStart,
    @Default("") String timeEnd,
    @Default(0) int type,
    @Default(0) int applyScope,
    @Default("") String minOrderValue,
    @Default("") String totalQuantity,
    @Default("") String userLimtValue,
    @Default(true) bool isActive,
    @Default(false) bool isRequired,
    String? maxDiscountValue,
    List<int>? categoryIds,
    List<int>? productIds,
  }) = _UpdateVoucher;
  const factory AdminVoucherEvent.deleteVoucher({
    required int id,
  }) = _DeleteVoucher;
  const factory AdminVoucherEvent.chooseScopeVoucher({required int value}) =
      _ChooseScopeVoucher;
  const factory AdminVoucherEvent.chooseProductScope({
    required List<int> productIds,
  }) = _ChooseProductScope;
  const factory AdminVoucherEvent.chooseTypeVoucher({
    required int value,
  }) = _ChooseTypeVoucher;
  const factory AdminVoucherEvent.chooseTypeReceive({
    required int value,
  }) = _ChooseTypeReceive;
  const factory AdminVoucherEvent.getAllProducts() = _GetAllProducts;
  const factory AdminVoucherEvent.chooseProduct({
    required int productId,
    required bool isSelected,
  }) = _ChooseProduct;
  const factory AdminVoucherEvent.chooseAllProducts() = _ChooseAllProducts;
  const factory AdminVoucherEvent.searchProducts({required String search}) =
      _SearchProducts;
  const factory AdminVoucherEvent.selectProducts() = _SelectProducts;
  const factory AdminVoucherEvent.loadMoreProduct() = _LoadMoreProduct;
  const factory AdminVoucherEvent.clearAllInformations() = _ClearAllInformations;
  const factory AdminVoucherEvent.setInitialInformations({required Voucher voucher}) = _SetInitialInformations;
  const factory AdminVoucherEvent.setInitialProductIds({required List<int> productIds}) = _SetInitialProductIds;
  const factory AdminVoucherEvent.changeTab(int index) = _ChangeTab;
  const factory AdminVoucherEvent.getAvailableVouchers() = _GetAvailableVouchers;
  const factory AdminVoucherEvent.getDisabledVouchers() = _GetDisabledVouchers;
  const factory AdminVoucherEvent.updateStatusVoucher({required int id, required int isActive}) = _UpdateStatusVoucher;
}
