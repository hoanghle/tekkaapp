import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:tekka_flutter_project/usecases/auth_usecase.dart';
import 'package:tekka_flutter_project/core/constants/regexes.dart';
import '../../../../models/auth/auth_response.dart';

part 'register_event.dart';
part 'register_state.dart';
part 'register_bloc.freezed.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final AuthUsecases _authUsecases = AuthUsecases();
  Timer? _countdownTimer;
  RegisterBloc() : super(const RegisterState.initial()) {
    on<_RegisterEventRegister>(_handleRegister);
    on<_RegisterEventValidateRegister>(_handleValidateRegister);
    on<_RegisterEventVerifyAccount>(_handleVerifyAccount);
    on<_RegisterEventResendOTP>(_handleResendOTP);
    on<_RegisterEventStartCountdown>(_handleStartCountdown);
    on<_RegisterEventTickCountdown>(_handleTickCountdown);
    on<_RegisterEventTickPolicyBox>(_handleTickPolicyBox);
  }

  @override
  Future<void> close() {
    _countdownTimer?.cancel();
    return super.close();
  }

  FutureOr<void> _handleRegister(
    _RegisterEventRegister event,
    Emitter<RegisterState> emit,
  ) async {
    emit(const RegisterState.loading());
    final AuthResponse authResponse = await _authUsecases.register(
      fullName: event.name,
      phone: event.phone,
      email: event.email,
      password: event.password,
      rePassword: event.rePassword,
    );
    if (authResponse.status == true) {
      emit(const RegisterState.success());
    } else {
      emit(RegisterState.registerError(authResponse.message));
      emit(const RegisterState.initial());
    }
  }

  FutureOr<void> _handleValidateRegister(
    _RegisterEventValidateRegister event,
    Emitter<RegisterState> emit,
  ) async {
    if (state is Initial) {
      final initialState = state as Initial;

      String? nameError;
      String? emailError;
      String? phoneError;
      String? passwordError;
      String? rePasswordError;

      if (event.name.isEmpty) {
        nameError = "Không được để trống";
      }

      if (event.phone.isEmpty) {
        phoneError = "Không được để trống";
      } else if (!AppRegex.phoneRegex.hasMatch(event.phone.trim())) {
        phoneError = "Định dạng số điện thoại không đúng";
      }

      if (event.email.isEmpty) {
        emailError = "Không được để trống";
      } else if (!AppRegex.emailRegex.hasMatch(event.email.trim())) {
        emailError = "Định dạng email không đúng";
      }

      if (event.password.isEmpty) {
        passwordError = "Không được để trống";
      } else if (!AppRegex.passwordRegex.hasMatch(event.password.trim())) {
        passwordError =
            "Mật khẩu phải có ít nhất 6 chữ số và 1 chữ cái viết hoa";
      }

      if (event.rePassword.isEmpty) {
        rePasswordError = "Không được để trống";
      } else if (event.password != event.rePassword) {
        rePasswordError = "Mật khẩu không trùng khớp";
      }

      final bool isValid = nameError == null &&
          phoneError == null &&
          emailError == null &&
          passwordError == null &&
          rePasswordError == null;
      emit(
        initialState.copyWith(
          nameError: nameError,
          phoneError: phoneError,
          emailError: emailError,
          passwordError: passwordError,
          rePasswordError: rePasswordError,
        ),
      );

      if (isValid) {
        add(RegisterEvent.register(
            name: event.name,
            phone: event.phone,
            email: event.email,
            password: event.password,
            rePassword: event.rePassword));
      } else {
        emit(const RegisterState.registerError(
            "Đã có lỗi xảy ra. Vui lòng thử lại"));
      }
    }
  }

  FutureOr<void> _handleVerifyAccount(
    _RegisterEventVerifyAccount event,
    Emitter<RegisterState> emit,
  ) async {
    if (state is Initial) {
      final initState = state as Initial;
      if (event.otp.isEmpty) {
        emit(
          initState.copyWith(
            otpError: "Không được để trống",
          ),
        );
      } else {
        emit(const RegisterState.loading());
        final response =
            await _authUsecases.verifyAccount(event.email, event.otp);
        if (response.status) {
          emit(const RegisterState.success());
        } else {
          emit(RegisterState.registerError(response.message));
          emit(const RegisterState.initial());
        }
      }
    } else if (state is RegisterError) {
      emit(const RegisterState.initial());
      if (event.otp.isEmpty) {
        emit(const Initial().copyWith(
          otpError: "Không được để trống",
        ));
      } else {
        emit(const RegisterState.loading());
        final response =
            await _authUsecases.verifyAccount(event.email, event.otp);
        if (response.status) {
          emit(const RegisterState.success());
        } else {
          emit(RegisterState.registerError(response.message));
          emit(const RegisterState.initial());
        }
      }
    }
  }

  FutureOr<void> _handleResendOTP(
    _RegisterEventResendOTP event,
    Emitter<RegisterState> emit,
  ) async {
    final response = await _authUsecases.resendOTP(event.email);
    if (response == true) {
      emit(const RegisterState.resendOTPSuccess());
      emit(const RegisterState.initial());
    } else {
      emit(const RegisterState.registerError(
          "Không thành công. Vui lòng thử lại"));
      emit(const RegisterState.initial());
    }
  }

  FutureOr<void> _handleStartCountdown(
    _RegisterEventStartCountdown event,
    Emitter<RegisterState> emit,
  ) async {
    if (state is! Initial) return;

    final initialState = state as Initial;
    _countdownTimer?.cancel();

    emit(initialState.copyWith(countdown: 30));

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isClosed) {
        add(const RegisterEvent.tickCountdown()); // Dùng add() thay vì emit()
      } else {
        timer.cancel();
      }
    });
  }

  FutureOr<void> _handleTickCountdown(
    _RegisterEventTickCountdown event,
    Emitter<RegisterState> emit,
  ) async {
    if (state is Initial) {
      final currentState = state as Initial;

      if (currentState.countdown > 0) {
        emit(currentState.copyWith(countdown: currentState.countdown - 1));
      } else {
        _countdownTimer?.cancel();
      }
    } else {
      _countdownTimer?.cancel();
    }
  }

  FutureOr<void> _handleTickPolicyBox(
    _RegisterEventTickPolicyBox event,
    Emitter<RegisterState> emit,
  ) async {
    try {
      if (state is Initial) {
        final initState = state as Initial;
        emit(initState.copyWith(isTickedPolicyBox: event.isTick));
      }
    } catch (e) {
      print("get error at _handleTickPolicyBox: $e");

    }
  }
}
