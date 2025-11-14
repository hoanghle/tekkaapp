import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'voucher_event.dart';
part 'voucher_state.dart';
part 'voucher_bloc.freezed.dart';

class VoucherBloc extends Bloc<VoucherEvent, VoucherState> {
  VoucherBloc() : super(const VoucherState.initial()) {
    on<VoucherEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
