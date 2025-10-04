part of 'forget_password_bloc.dart';

@freezed
class ForgetPasswordState with _$ForgetPasswordState {
  const factory ForgetPasswordState.initial() = Initial;
  const factory ForgetPasswordState.loading() = Loading;
  const factory ForgetPasswordState.loaded({
    String? emailError,
    String? otpError,
    String? message,
  }) = Loaded;
  const factory ForgetPasswordState.success() = Success;
  const factory ForgetPasswordState.error(String errorMessage) = Error;

  const ForgetPasswordState._();

  String? get emailError => mapOrNull(loaded: (value) => value.emailError);
  String? get otpError => mapOrNull(loaded: (value) => value.otpError);
  String? get message => mapOrNull(loaded: (value) => value.message);
  String get errorMessage => mapOrNull(error: (value) => value.errorMessage) ?? "";
}
