part of 'voucher_bloc.dart';

@freezed
class VoucherEvent with _$VoucherEvent {
  const factory VoucherEvent.loadVouchers(List<int> productIds) = _LoadVouchers;
  const factory VoucherEvent.applyVoucherCode({
    required String code,
    required List<int> productIds,
  }) = _ApplyVoucherCode;
  const factory VoucherEvent.selectVoucher({Voucher? voucher}) = _SelectVoucher;
}
