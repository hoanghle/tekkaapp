import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../models/voucher/voucher.dart';
import '../../../../usecases/voucher_usecase.dart';

part 'voucher_event.dart';
part 'voucher_state.dart';
part 'voucher_bloc.freezed.dart';

class VoucherBloc extends Bloc<VoucherEvent, VoucherState> {
  VoucherBloc() : super(const VoucherState.initial()) {
    on<_LoadVouchers>(_onLoadVouchers);
    on<_ApplyVoucherCode>(_onApplyVoucherCode);
    on<_SelectVoucher>(_onSelectVoucher);
  }

  Future<void> _onLoadVouchers(
      _LoadVouchers event,
      Emitter<VoucherState> emit,
      ) async {
    emit(const VoucherState.loading());
    try {
      final List<Voucher> availableVouchers = await VoucherUsecase().getUserAvailableVouchers(event.productIds);
      final List<Voucher> allVouchers = await VoucherUsecase().getAllVouchers();

      emit(VoucherState.loaded(
        availableVouchers: availableVouchers,
        allVouchers: allVouchers,
        selectedVoucher: null,
      ));
    } catch (e) {
      emit(VoucherState.error(message: 'Không thể tải voucher: $e'));
    }
  }

  Future<void> _onApplyVoucherCode(
      _ApplyVoucherCode event,
      Emitter<VoucherState> emit,
      ) async {
    final currentState = state;
    emit(const VoucherState.applyingCode());

    try {
      final result = await VoucherUsecase().applyVoucherByCode(event.code);

      if (result['success'] == true) {
        final availableVouchers = await VoucherUsecase().getUserAvailableVouchers(event.productIds);
        final allVouchers = await VoucherUsecase().getAllVouchers();

        final currentSelected = currentState is Loaded ? (currentState as Loaded).selectedVoucher : null;
        emit(VoucherState.loaded(
          availableVouchers: availableVouchers,
          allVouchers: allVouchers,
          selectedVoucher: currentSelected,
        ));

        emit(VoucherState.codeApplied(
          message: result['message'] ?? 'Áp dụng mã thành công',
        ));
      } else {
        emit(VoucherState.error(
          message: result['message'] ?? 'Không thể áp dụng mã',
        ));

        if (currentState is Loaded) {
          emit(currentState);
        }
      }
    } catch (e) {
      emit(VoucherState.error(message: 'Lỗi: $e'));

      if (currentState is Loaded) {
        emit(currentState);
      }
    }
  }

  void _onSelectVoucher(
    _SelectVoucher event,
    Emitter<VoucherState> emit,
  ) {
    if (state is Loaded) {
      final currentState = state as Loaded;
      emit(currentState.copyWith(selectedVoucher: event.voucher));
    }
  }
}
