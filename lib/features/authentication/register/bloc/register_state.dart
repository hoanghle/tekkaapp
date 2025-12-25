part of 'register_bloc.dart';

@freezed
class RegisterState with _$RegisterState {
  const factory RegisterState.initial({
    String? nameError,
    String? phoneError,
    String? emailError,
    String? passwordError,
    String? rePasswordError,
    String? otpError,
    @Default(0) int countdown,
    @Default(false) bool isTickedPolicyBox,
  }) = Initial;
  const factory RegisterState.loading() = Loading;
  const factory RegisterState.success() = Success;
  const factory RegisterState.resendOTPSuccess() = ResendOTPSuccess;
  const factory RegisterState.registerError(String message) = RegisterError;

  const RegisterState._();

  String? get nameError => mapOrNull(initial: (value) => value.nameError);
  String? get phoneError => mapOrNull(initial: (value) => value.phoneError);
  String? get emailError => mapOrNull(initial: (value) => value.emailError);
  String? get passwordError =>
      mapOrNull(initial: (value) => value.passwordError);
  String? get rePasswordError =>
      mapOrNull(initial: (value) => value.rePasswordError);
  String? get otpError => mapOrNull(initial: (value) => value.otpError);
  bool get isTickedPolicyBox => mapOrNull(initial: (value) => value.isTickedPolicyBox) ?? false;
}
