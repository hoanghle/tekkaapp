import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/core/constants/regexes.dart';
import 'package:tekka_flutter_project/models/auth/auth_response.dart';
import 'package:tekka_flutter_project/usecases/auth_usecase.dart';

part 'reset_password_event.dart';
part 'reset_password_state.dart';
part 'reset_password_bloc.freezed.dart';

class ResetPasswordBloc extends Bloc<ResetPasswordEvent, ResetPasswordState> {
  final AuthUsecases _authUsecases = AuthUsecases();
  ResetPasswordBloc() : super(const ResetPasswordState.initial()) {
    on<_ResetPassword>(_handleResetPassword);
  }

  FutureOr<void> _handleResetPassword(
    _ResetPassword event,
    Emitter<ResetPasswordState> emit,
  ) async {
    String? passwordError;
    String? confirmedPasswordError;

    if (event.newPassword.isEmpty) {
      passwordError = "Không được để trống";
    } else if (!AppRegex.passwordRegex.hasMatch(event.newPassword)) {
      passwordError = "Mật khẩu phải có ít nhất 6 chữ số và 1 chữ cái in hoa";
    }

    if (event.confirmedPassword.isEmpty) {
      confirmedPasswordError = "Không được để trống";
    } else if (event.confirmedPassword != event.newPassword) {
      confirmedPasswordError = "Mật khẩu không khớp";
    }

    final bool isValid =
        passwordError == null && confirmedPasswordError == null;

    if (isValid) {
      emit(const ResetPasswordState.loading());
      final AuthResponse authResponse = await _authUsecases.resetPassword(
        email: event.email,
        confirmedPassword: event.confirmedPassword,
        newPassword: event.newPassword,
      );
      if (authResponse.status) {
        emit(const ResetPasswordState.success());
      } else {
        emit(ResetPasswordState.error(authResponse.message));
      }
    } else {
      emit(
        ResetPasswordState.loaded(
          passwordError: passwordError,
          confirmPasswordError: confirmedPasswordError,
        ),
      );
    }
  }
}
