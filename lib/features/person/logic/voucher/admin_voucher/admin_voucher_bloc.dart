import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/models/voucher/voucher.dart';
import 'package:tekka_flutter_project/usecases/voucher_usecase.dart';

part 'admin_voucher_event.dart';
part 'admin_voucher_state.dart';
part 'admin_voucher_bloc.freezed.dart';

class AdminVoucherBloc extends Bloc<AdminVoucherEvent, AdminVoucherState> {
  final VoucherUsecase _voucherUsecase = VoucherUsecase();
  AdminVoucherBloc() : super(const AdminVoucherState.initial()) {
    on<_Started>(_handleStarted);
    on<_GetVouchers>(_handleGetVouchers);
    on<_CreateVoucher>(_handleCreateVoucher);
    on<_ChooseTypeVoucher>(_handleChooseTypeVoucher);
    on<_ChooseScopeVoucher>(_handleChooseScopeVoucher);
  }

  FutureOr<void> _handleStarted(
    _Started event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      add(const AdminVoucherEvent.getVouchers());
    } catch (e) {
      print("Error at _handleStarted: $e");
      emit(const AdminVoucherState.error("Đã có lỗi xảy ra khi tải voucher"));
    }
  }

  FutureOr<void> _handleGetVouchers(
    AdminVoucherEvent event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      emit(const AdminVoucherState.loading());
      final List<Voucher> vouchers = await _voucherUsecase.getAllVouchers();
      emit(AdminVoucherState.loaded(vouchers: vouchers));
    } catch (e) {
      print("Error at _handleGetVouchers: $e");
      emit(const AdminVoucherState.error("Đã có lỗi xảy ra khi tải voucher"));
    }
  }

  FutureOr<void> _handleCreateVoucher(
    _CreateVoucher event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(const AdminVoucherState.loading());
        final Voucher? newVoucher = await _voucherUsecase.createVoucher(
          code: event.code,
          name: event.name,
          value: event.value,
          description: event.description,
          timeStart: event.timeStart,
          timeEnd: event.timeEnd,
          type: event.type,
          minOrderValue: event.minOrderValue,
          maxDiscountValue: event.maxDiscountValue,
          totalQuantity: event.totalQuantity,
          userLimtValue: event.userLimtValue,
          applyScope: event.applyScope,
          isActive: event.isActive,
        );
        if (newVoucher != null) {
          final updatedVouchers = List<Voucher>.from(loadedState.vouchers)
            ..add(newVoucher);
          emit(const Loaded(
            message: "Tạo voucher thành công",
          ));
          emit(Loaded(
            vouchers: updatedVouchers,
            message: null,
          ));
        } else {
          emit(loadedState.copyWith(
              message: "Đã có lỗi xảy ra trong quá trình tạo voucher"));
          emit(loadedState.copyWith(message: null));
        }
      }
    } catch (e) {
      print("Error at _handleCreateVoucher: $e");
      emit(const AdminVoucherState.error("Đã có lỗi xảy ra khi tạo voucher"));
    }
  }

  FutureOr<void> _handleChooseTypeVoucher(
    _ChooseTypeVoucher event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(selectedTypeValue: event.value));
      }
    } catch (e) {
      print("Error at _handleChooseTypeVoucher: $e");
      emit(const AdminVoucherState.error(
          "Đã có lỗi xảy ra khi chọn loại voucher"));
    }
  }

  FutureOr<void> _handleChooseScopeVoucher(
    _ChooseScopeVoucher event,
    Emitter<AdminVoucherState> emit,
  ) async {
    try {
      if (state is Loaded) {
        final loadedState = state as Loaded;
        emit(loadedState.copyWith(selectedScopeValue: event.value));
      }
    } catch (e) {
      print("Error at _handleChooseScopeVoucher: $e");
      emit(const AdminVoucherState.error(
          "Đã có lỗi xảy ra khi chọn phạm vi áp dụng voucher"));
    }
  }
}
