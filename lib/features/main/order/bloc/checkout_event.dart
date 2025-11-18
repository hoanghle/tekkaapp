part of 'checkout_bloc.dart';

@freezed
class CheckoutEvent with _$CheckoutEvent {
  const factory CheckoutEvent.loadAddresses({required int userId}) = _LoadAddresses;
  const factory CheckoutEvent.selectAddress({required UserAddress address}) = _SelectAddress;
  const factory CheckoutEvent.selectVoucher({Voucher? voucher}) = _SelectVoucher;
  const factory CheckoutEvent.selectPaymentMethod({required String method}) = _SelectPaymentMethod;
  const factory CheckoutEvent.selectDeliveryMethod({required String method}) = _SelectDeliveryMethod;
}
