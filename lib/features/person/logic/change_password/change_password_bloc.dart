import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/core/constants/regexes.dart';
import 'package:tekka_flutter_project/usecases/auth_usecase.dart';
import 'package:tekka_flutter_project/usecases/user_usecase.dart';

part 'change_password_event.dart';
part 'change_password_state.dart';
part 'change_password_bloc.freezed.dart';

class ChangePasswordBloc
    extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  final AuthUsecases _authUsecases = AuthUsecases();
  ChangePasswordBloc() : super(const ChangePasswordState.initial()) {
    on<_ChangePassword>(_handleChangePassword);
  }

  FutureOr<void> _handleChangePassword(
    _ChangePassword event,
    Emitter<ChangePasswordState> emit,
  ) async {
    try {
      String? oldPasswordError;
      String? newPasswordError;
      String? confirmedPasswordError;

      if (event.oldPassword.isEmpty) {
        oldPasswordError = "Không được để trống";
      } else if (!AppRegex.passwordRegex.hasMatch(event.oldPassword)) {
        oldPasswordError =
            "Mật khẩu phải có ít nhất 6 ký tự và 1 chữ cái in hoa";
      }

      if (event.newPassword.isEmpty) {
        newPasswordError = "Không được để trống";
      } else if (!AppRegex.passwordRegex.hasMatch(event.newPassword)) {
        newPasswordError =
            "Mật khẩu phải có ít nhất 6 ký tự và 1 chữ cái in hoa";
      }

      if (event.confirmPassword.isEmpty) {
        confirmedPasswordError = "Không được để trống";
      } else if (event.confirmPassword != event.newPassword) {
        confirmedPasswordError = "Mật khẩu không trùng khớp";
      }

      final bool isValid = oldPasswordError == null &&
          newPasswordError == null &&
          confirmedPasswordError == null;
      if (!isValid) {
        emit(ChangePasswordState.loaded(
          oldPasswordError: oldPasswordError,
          newPasswordError: newPasswordError,
          confirmPasswordError: confirmedPasswordError,
        ));
      } else {
        emit(const ChangePasswordState.loading());
        final bool isChangePasswordSuccess = await _authUsecases.changePassword(
          oldPassword: event.oldPassword.trim(),
          newPassword: event.newPassword.trim(),
          confirmedPassword: event.confirmPassword.trim(),
        );
        if (isChangePasswordSuccess) {
          emit(const ChangePasswordState.loaded(message: "Đổi mật khẩu thành công"));
          emit(const ChangePasswordState.loaded(message: null));
        } else {
          emit(const ChangePasswordState.loaded(message: "Mật khẩu cũ không đúng"));
          emit(const ChangePasswordState.loaded(message: null));
        }
      }
    } catch (e) {
      emit(const ChangePasswordState.error(
          "Đã có lỗi xảy ra, vui lòng thử lại!"));
    }
  }
}
