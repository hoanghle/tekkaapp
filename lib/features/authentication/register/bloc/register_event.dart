part of 'register_bloc.dart';

@freezed
class RegisterEvent with _$RegisterEvent {
  const factory RegisterEvent.started() = _Started;

  const factory RegisterEvent.register({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String rePassword,
  }) = _RegisterEventRegister;

  const factory RegisterEvent.validateRegister({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String rePassword,
  }) = _RegisterEventValidateRegister;

  const factory RegisterEvent.verifyAccount({
    required String email,
    required String otp,
  }) = _RegisterEventVerifyAccount;

  const factory RegisterEvent.resendOTP({required String email}) =
      _RegisterEventResendOTP;

  const factory RegisterEvent.startCountdown() = _RegisterEventStartCountdown;
  const factory RegisterEvent.tickCountdown() = _RegisterEventTickCountdown;
  const factory RegisterEvent.tickPolicyBox(bool isTick) = _RegisterEventTickPolicyBox;
}
