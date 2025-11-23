import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/core/constants/regexes.dart';
import 'package:tekka_flutter_project/core/services/firebase_management.dart';
import 'package:tekka_flutter_project/models/auth/auth_response.dart';
import 'package:tekka_flutter_project/usecases/auth_usecase.dart';

part 'login_event.dart';
part 'login_state.dart';
part 'login_bloc.freezed.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthUsecases _authUsecase = AuthUsecases();
  LoginBloc() : super(const LoginState.initial()) {
    on<_Login>(_handleLogin);
  }

  FutureOr<void> _handleLogin(
    _Login event,
    Emitter<LoginState> emit,
  ) async {
    String? emailError;
    String? passwordError;
    
    if (event.email.isEmpty) {
      emailError = "Không được để trống";
    } else if (!AppRegex.emailRegex.hasMatch(event.email.trim())) {
      emailError = "Định dạng email không đúng";
    }

    if (event.password.isEmpty) {
      passwordError = "Không được để trống";
    } else if (!AppRegex.passwordRegex.hasMatch(event.password)) {
      passwordError = "Mật khẩu phải có ít nhất 6 chữ số và 1 chữ cái in hoa";
    }

    final isValid = emailError == null && passwordError == null;

    if (!isValid) {
      emit(
        LoginState.loaded(
          emailError: emailError,
          passwordError: passwordError,
        ),
      );
    } else {
      emit(const LoginState.loading());
      final AuthResponse authResponse = await _authUsecase.login(
        email: event.email.trim(),
        password: event.password.trim(),
      );
      if (authResponse.statusCode == 401) {
        await _authUsecase.resendOTP(event.email.trim());
        emit(const LoginState.notVerified());
      } else if (authResponse.status == true) {
        if (authResponse.accessToken != null) {
          await FirebaseManagementService().initFCM(authResponse.accessToken!);
          print("done init fcm");
        }
        emit(const LoginState.success());
      } else {
        emit(LoginState.error(authResponse.message));
      }
    }
  }
}
