import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';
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
    on<_ChooseTypeReceive>(_handleChooseTypeReceive);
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
    String? nameError;
    String? codeError;
    String? valueError;
    String? maxOrderValueError;
    String? amountError;
    String? amountPerPersionError;
    String? timeStartError;
    String? timeEndError;
    String? descriptionError;

    if (event.name.isEmpty) {
      nameError = "Vui lòng nhập tên voucher";
    }
    if (event.code.isEmpty) {
      codeError = "Vui lòng không bỏ trống";
    }
    if (event.value.isEmpty) {
      valueError = "Vui lòng không bỏ trống";
    }
    if (event.maxDiscountValue.isEmpty) {
      maxOrderValueError = "Vui lòng không bỏ trống";
    }
    if (event.totalQuantity.isEmpty) {
      amountError = "Vui lòng không bỏ trống";
    }
    if (event.userLimtValue.isEmpty) {
      amountPerPersionError = "Vui lòng không bỏ trống";
    }
    if (event.timeStart.isEmpty) {
      timeStartError = "Vui lòng không bỏ trống";
    }
    if (event.timeEnd.isEmpty) {
      timeEndError = "Vui lòng không bỏ trống";
    }
    if (event.description.isEmpty) {
      descriptionError = "Vui lòng không bỏ trống";
    }

    bool isValid = nameError == null &&
        codeError == null &&
        valueError == null &&
        maxOrderValueError == null &&
        amountError == null &&
        amountPerPersionError == null &&
        timeStartError == null &&
        timeEndError == null &&
        descriptionError == null;

    if (!isValid) {
      emit(AdminVoucherState.loaded(
        vouchers: state.vouchers,
        nameError: nameError,
        codeError: codeError,
        valueError: valueError,
        maxOrderValueError: maxOrderValueError,
        amountError: amountError,
        amountPerPersionError: amountPerPersionError,
        timeStartError: timeStartError,
        timeEndError: timeEndError,
        descriptionError: descriptionError,
      ));
      return;
    } else {
      try {
        if (state is Loaded) {
          final loadedState = state as Loaded;
          emit(const AdminVoucherState.loading());

          final inputFormat = DateFormat('dd/MM/yyyy HH:mm');
          final timeStart = inputFormat.parse(event.timeStart);
          final timeEnd = inputFormat.parse(event.timeEnd);
          
          final Voucher? newVoucher = await _voucherUsecase.createVoucher(
            code: event.code,
            name: event.name,
            value: int.parse(event.value),
            description: event.description,
            timeStart: timeStart,
            timeEnd: timeEnd,
            type: event.type == 0 ? "fixed" : "percent",
            minOrderValue: int.parse(event.minOrderValue),
            maxDiscountValue: int.parse(event.maxDiscountValue),
            totalQuantity: int.parse(event.totalQuantity),
            userLimtValue: int.parse(event.userLimtValue),
            applyScope: event.applyScope == 0 ? "all" : "specific",
            isActive: event.isActive,
            isRequired: event.isRequired,
          );
          if (newVoucher != null) {
            final updatedVouchers = List<Voucher>.from(loadedState.vouchers)
              ..add(newVoucher);
            emit(const AdminVoucherState.loaded(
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

  FutureOr<void> _handleChooseTypeReceive(
    _ChooseTypeReceive event,
    Emitter<AdminVoucherState> emit,
  ) async {
    if (state is Loaded) {
      final loadedState = state as Loaded;
      emit(loadedState.copyWith(selectedTypeReceive: event.value));
    }
  }
}
