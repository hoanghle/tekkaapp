part of 'voucher_bloc.dart';

@freezed
class VoucherEvent with _$VoucherEvent {
  const factory VoucherEvent.loadVouchers() = _LoadVouchers;
  const factory VoucherEvent.applyVoucherCode({required String code}) = _ApplyVoucherCode;
  const factory VoucherEvent.selectVoucher({Voucher? voucher}) = _SelectVoucher;
}
