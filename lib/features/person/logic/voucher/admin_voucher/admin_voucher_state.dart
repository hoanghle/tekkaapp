part of 'admin_voucher_bloc.dart';

@freezed
class AdminVoucherState with _$AdminVoucherState {
  const factory AdminVoucherState.initial() = Initial;
  const factory AdminVoucherState.loading() = Loading;
  const factory AdminVoucherState.loaded({
    @Default([]) List<Voucher> vouchers,
    int? selectedScopeValue,
    List<int>? selectedProductIds,
    int? selectedTypeValue,
    String? message,
  }) = Loaded;
  const factory AdminVoucherState.error(String errorMessage) = Error;

  const AdminVoucherState._();

  List<Voucher> get vouchers => mapOrNull(loaded: (state) => state.vouchers) ?? [];
  String? get message => mapOrNull(loaded: (state) => state.message);
  int? get selectedScopeValue =>
      mapOrNull(loaded: (state) => state.selectedScopeValue);
  List<int>? get selectedProductIds =>
      mapOrNull(loaded: (state) => state.selectedProductIds);
  int? get selectedTypeValue =>
      mapOrNull(loaded: (state) => state.selectedTypeValue);
  String get errorMessage =>
      mapOrNull(error: (state) => state.errorMessage) ?? "";
}
