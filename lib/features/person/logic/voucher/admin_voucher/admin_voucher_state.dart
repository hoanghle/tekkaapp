part of 'admin_voucher_bloc.dart';

@freezed
class AdminVoucherState with _$AdminVoucherState {
  const factory AdminVoucherState.initial() = Initial;
  const factory AdminVoucherState.loading() = Loading;
  const factory AdminVoucherState.loaded({
    @Default([]) List<Voucher> vouchers,
    @Default(0) int selectedScopeValue,
    List<int>? selectedProductIds,
    @Default(0) int selectedTypeValue,
    @Default(0) int selectedTypeReceive,
    String? message,
    String? nameError,
    String? codeError,
    String? valueError,
    String? maxOrderValueError,
    String? amountError,
    String? amountPerPersionError,
    String? timeStartError,
    String? timeEndError,
    String? descriptionError,
  }) = Loaded;
  const factory AdminVoucherState.error(String errorMessage) = Error;

  const AdminVoucherState._();

  List<Voucher> get vouchers => mapOrNull(loaded: (state) => state.vouchers) ?? [];
  String? get message => mapOrNull(loaded: (state) => state.message);
  int get selectedScopeValue =>
      mapOrNull(loaded: (state) => state.selectedScopeValue) ?? 1;
  List<int>? get selectedProductIds =>
      mapOrNull(loaded: (state) => state.selectedProductIds);
  int get selectedTypeValue =>
      mapOrNull(loaded: (state) => state.selectedTypeValue) ?? 1;
  int get selectedTypeReceive =>
      mapOrNull(loaded: (state) => state.selectedTypeReceive) ?? 1;
  String get errorMessage =>
      mapOrNull(error: (state) => state.errorMessage) ?? "";
  String? get nameError => mapOrNull(loaded: (state) => state.nameError);
  String? get typeError => mapOrNull(loaded: (state) => state.typeError);
  String? get scopeError => mapOrNull(loaded: (state) => state.scopeError);
  String? get codeError => mapOrNull(loaded: (state) => state.codeError);
  String? get valueError => mapOrNull(loaded: (state) => state.valueError);
  String? get maxOrderValueError =>
      mapOrNull(loaded: (state) => state.maxOrderValueError);
  String? get amountError => mapOrNull(loaded: (state) => state.amountError);
  String? get amountPerPersionError =>
      mapOrNull(loaded: (state) => state.amountPerPersionError);
  String? get timeStartError => mapOrNull(loaded: (state) => state.timeStartError);
  String? get timeEndError => mapOrNull(loaded: (state) => state.timeEndError);
  String? get descriptionError =>
      mapOrNull(loaded: (state) => state.descriptionError);
}
