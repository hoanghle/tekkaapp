part of 'voucher_bloc.dart';

@freezed
class VoucherState with _$VoucherState {
  const factory VoucherState.initial() = Initial;
  const factory VoucherState.loading() = Loading;
  const factory VoucherState.loaded({
    required List<Voucher> availableVouchers,
    required List<Voucher> allVouchers,
    Voucher? selectedVoucher,
  }) = Loaded;
  const factory VoucherState.applyingCode() = ApplyingCode;
  const factory VoucherState.codeApplied({required String message}) = CodeApplied;
  const factory VoucherState.error({required String message}) = Error;
}
