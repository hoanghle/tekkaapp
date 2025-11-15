import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/address/user_address_model.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';
import 'package:tekka_flutter_project/usecases/user_usecase.dart';

part 'checkout_event.dart';
part 'checkout_state.dart';
part 'checkout_bloc.freezed.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc() : super(const CheckoutState.initial()) {
    on<_LoadAddresses>(_onLoadAddresses);
    on<_SelectAddress>(_onSelectAddress);
    on<_SelectVoucher>(_onSelectVoucher);
    on<_SelectPaymentMethod>(_onSelectPaymentMethod);
    on<_SelectDeliveryMethod>(_onSelectDeliveryMethod);
  }

  final UserUsecases _userUsecases = UserUsecases();

  Future<void> _onLoadAddresses(
    _LoadAddresses event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(const CheckoutState.loading());
    try {
      final addresses = await _userUsecases.getUserAddress(event.userId);
      
      // Select default address or first address
      UserAddress? selectedAddress;
      if (addresses.isNotEmpty) {
        selectedAddress = addresses.firstWhere(
          (addr) => addr.isDefault == 1,
          orElse: () => addresses.first,
        );
      }

      emit(CheckoutState.loaded(
        addresses: addresses,
        selectedAddress: selectedAddress,
      ));
    } catch (e) {
      emit(CheckoutState.error(message: e.toString()));
    }
  }

  void _onSelectAddress(
    _SelectAddress event,
    Emitter<CheckoutState> emit,
  ) {
    final currentState = state;
    if (currentState is Loaded) {
      emit(currentState.copyWith(selectedAddress: event.address));
    }
  }

  void _onSelectVoucher(
    _SelectVoucher event,
    Emitter<CheckoutState> emit,
  ) {
    final currentState = state;
    if (currentState is Loaded) {
      emit(currentState.copyWith(selectedVoucher: event.voucher));
    }
  }

  void _onSelectPaymentMethod(
    _SelectPaymentMethod event,
    Emitter<CheckoutState> emit,
  ) {
    final currentState = state;
    if (currentState is Loaded) {
      emit(currentState.copyWith(selectedPaymentMethod: event.method));
    }
  }

  void _onSelectDeliveryMethod(
    _SelectDeliveryMethod event,
    Emitter<CheckoutState> emit,
  ) {
    final currentState = state;
    if (currentState is Loaded) {
      emit(currentState.copyWith(selectedDeliveryMethod: event.method));
    }
  }
}
