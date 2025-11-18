part of 'checkout_bloc.dart';

@freezed
class CheckoutState with _$CheckoutState {
  const factory CheckoutState.initial() = Initial;
  
  const factory CheckoutState.loading() = Loading;
  
  const factory CheckoutState.loaded({
    required List<UserAddress> addresses,
    UserAddress? selectedAddress,
    Voucher? selectedVoucher,
    @Default('COD') String selectedPaymentMethod,
    @Default('standard') String selectedDeliveryMethod,
  }) = Loaded;
  
  const factory CheckoutState.error({required String message}) = Error;
}
