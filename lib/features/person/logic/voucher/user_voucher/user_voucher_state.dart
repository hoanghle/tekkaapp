part of 'user_voucher_bloc.dart';

@freezed
class UserVoucherState with _$UserVoucherState {
  const factory UserVoucherState.initial() = Initial;
  const factory UserVoucherState.loading() = Loading;
  const factory UserVoucherState.loaded({
    @Default([]) List<Voucher> listVoucher,
    String? message,
  }) = Loaded;
  const factory UserVoucherState.error(String errorMessage) = Error;

  const UserVoucherState._();

  List<Voucher> get vouchers => mapOrNull(loaded: (state) => state.listVoucher) ?? [];
  String? get message => mapOrNull(loaded: (state) => state.message);
  String get errorMessage => mapOrNull(error: (state) => state.errorMessage) ?? '';
}
