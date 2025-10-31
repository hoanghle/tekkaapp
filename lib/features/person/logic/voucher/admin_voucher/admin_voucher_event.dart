part of 'admin_voucher_bloc.dart';

@freezed
class AdminVoucherEvent with _$AdminVoucherEvent {
  const factory AdminVoucherEvent.started() = _Started;
  const factory AdminVoucherEvent.getVouchers() = _GetVouchers;
  const factory AdminVoucherEvent.createVoucher({
    @Default("") String code,
    @Default("") String name,
    @Default(0) int value,
    @Default("") String description,
    required DateTime timeStart,
    required DateTime timeEnd,
    @Default("") String type,
    @Default(0) int minOrderValue,
    @Default(0) int maxDiscountValue,
    @Default(0) int totalQuantity,
    @Default(0) int userLimtValue,
    @Default("") String applyScope,
    @Default(true) bool isActive,
    List<int>? categoryIds,
    List<int>? productIds,
  }) = _CreateVoucher;
  const factory AdminVoucherEvent.updateVoucher({
    required int id,
    @Default("") String code,
    @Default("") String name,
    @Default(0) int value,
    @Default("") String description,
    required DateTime timeStart,
    required DateTime timeEnd,
    @Default("") String type,
    @Default(0) int minOrderValue,
    @Default(0) int maxDiscountValue,
    @Default(0) int totalQuantity,
    @Default(0) int userLimtValue,
    @Default("") String applyScope,
    @Default(true) bool isActive,
    List<int>? categoryIds,
    List<int>? productIds,
  }) = _UpdateVoucher;
  const factory AdminVoucherEvent.deleteVoucher({
    required int id,
  }) = _DeleteVoucher;
  const factory AdminVoucherEvent.chooseScopeVoucher({
    required int value
  }) = _ChooseScopeVoucher;
  const factory AdminVoucherEvent.chooseProductScope({
    required List<int> productIds,
  }) = _ChooseProductScope;
  const factory AdminVoucherEvent.chooseTypeVoucher({
    required int value,
  }) = _ChooseTypeVoucher;
}