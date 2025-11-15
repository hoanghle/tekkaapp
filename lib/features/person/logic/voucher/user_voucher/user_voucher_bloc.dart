import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';
import 'package:tekka_flutter_project/usecases/voucher_usecase.dart';

part 'user_voucher_event.dart';
part 'user_voucher_state.dart';
part 'user_voucher_bloc.freezed.dart';

class UserVoucherBloc extends Bloc<UserVoucherEvent, UserVoucherState> {
  final VoucherUsecase _voucherUsecase = VoucherUsecase();
  UserVoucherBloc() : super(const UserVoucherState.initial()) {
    on<_Started>(_handleStarted);
    on<_GetVouchers>(_handleGetUserVouchers);
    on<_ApplyVoucher>(_handleApplyVoucher);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<UserVoucherState> emit,
  ) async {
    try {
      add(const UserVoucherEvent.getVouchers());
    } catch (e) {
      print("Error at _handleStarted: $e");
      emit(const UserVoucherState.error("Xin vui lòng thử lại!"));
    }
  }

  FutureOr<void> _handleGetUserVouchers(
    _GetVouchers event,
    Emitter<UserVoucherState> emit,
  ) async {
    try {
      emit(const UserVoucherState.loading());
      final List<Voucher> vouchers =
          await _voucherUsecase.getUserAvailableVouchers();
      emit(UserVoucherState.loaded(listVoucher: vouchers));
    } catch (e) {
      print("Error at _handleGetUserVouchers: $e");
      emit(const UserVoucherState.error("Failed to load vouchers"));
    }
  }

  FutureOr<void> _handleApplyVoucher(
    _ApplyVoucher event,
    Emitter<UserVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const UserVoucherState.loading());
        final Map<String, dynamic> result =
            await _voucherUsecase.applyVoucherByCode(event.voucherCode);
        final bool success = result["success"] ?? false;
        if (success) {
          final List<Voucher> updatedVouchers =
              await _voucherUsecase.getUserAvailableVouchers();
          emit(const UserVoucherState.loaded(
            message: "Áp dụng voucher thành công",
          ));
          emit(UserVoucherState.loaded(
            listVoucher: updatedVouchers,
            message: null,
          ));
        } else {
          emit(loadedState.copyWith(
            message: result["message"] ?? "Áp dụng voucher thất bại",
          ));
          emit(loadedState.copyWith(message: null));
        }
      }
    } catch (e) {
      print("Error at _handleApplyVoucher: $e");
      emit(const UserVoucherState.error("Failed to apply voucher"));
    }
  }
}
