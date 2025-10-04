import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/core/constants/regexes.dart';
import 'package:tekka_flutter_project/usecases/auth_usecase.dart';

part 'forget_password_event.dart';
part 'forget_password_state.dart';
part 'forget_password_bloc.freezed.dart';

class ForgetPasswordBloc
    extends Bloc<ForgetPasswordEvent, ForgetPasswordState> {
  final AuthUsecases _authUsecases = AuthUsecases();
  ForgetPasswordBloc() : super(const ForgetPasswordState.initial()) {
    on<_SendOTP>(_handleSendOTP);
    on<_ConfirmOTP>(_handleConfirmOTP);
  }

  FutureOr<void> _handleSendOTP(
    _SendOTP event,
    Emitter<ForgetPasswordState> emit,
  ) async {
    String? emailError;

    if (event.email.isEmpty) {
      emailError = "Không được để trống";
    } else if (!AppRegex.emailRegex.hasMatch(event.email.trim())) {
      emailError = "Định dạng email không đúng";
    }

    final bool isValid = emailError == null;

    if (isValid) {
      emit(const ForgetPasswordState.loading());
      final bool isSuccess =
          await _authUsecases.sendForgetPasswordOTP(event.email);
      if (isSuccess) {
        emit(const ForgetPasswordState.loaded(message: "Gửi mã thành công!"));
      } else {
        emit(const ForgetPasswordState.error(
            "Đã có lỗi xảy ra. Vui lòng thử lại"));
      }
    } else {
      print("emailError: $emailError");
      emit(
        ForgetPasswordState.loaded(emailError: emailError),
      );
    }
  }

  FutureOr<void> _handleConfirmOTP(
    _ConfirmOTP event,
    Emitter<ForgetPasswordState> emit,
  ) async {
    String? emailError;
    String? codeError;

    if (event.email.isEmpty) {
      emailError = "Không được để trống";
    } else if (!AppRegex.emailRegex.hasMatch(event.email.trim())) {
      emailError = "Định dạng email không đúng";
    }

    if (event.providedCode.toString().isEmpty) {
      codeError = "Không được để trống";
    }

    final bool isValid = emailError == null && codeError == null;

    if (isValid) {
      emit(const ForgetPasswordState.loading());
      final bool isSuccess = await _authUsecases.confirmForgetPasswordOTP(
        email: event.email,
        providedCode: event.providedCode.toString(),
      );
      if (isSuccess) {
        emit(const ForgetPasswordState.success());
      } else {
        emit(const ForgetPasswordState.error("Mã OTP không đúng"));
      }
    } else {
      emit(
        ForgetPasswordState.loaded(
          emailError: emailError,
          otpError: codeError,
        ),
      );
    }
  }
}
