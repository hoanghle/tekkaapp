part of 'forget_password_bloc.dart';

@freezed
class ForgetPasswordEvent with _$ForgetPasswordEvent {
  const factory ForgetPasswordEvent.sendOTP(String email) = _SendOTP;
  const factory ForgetPasswordEvent.confirmOTP({
    required String email,
    required String providedCode,
  }) = _ConfirmOTP;
}