part of 'user_voucher_bloc.dart';

@freezed
class UserVoucherEvent with _$UserVoucherEvent {
  const factory UserVoucherEvent.started() = _Started;
  const factory UserVoucherEvent.getVouchers() = _GetVouchers;
  const factory UserVoucherEvent.applyVoucher(String voucherCode) = _ApplyVoucher;
}